import 'package:muru_domain/muru_domain.dart';
import 'package:test/test.dart';

/// REQ-DOC-008 / REQ-DOC-003
void main() {
  group('HouseholdFileKey [REQ-DOC-008]', () {
    test('[REQ-DOC-008] each household has an automatic key', () {
      final a = HouseholdFileKey.generate(HouseholdId('h-a'));
      final b = HouseholdFileKey.generate(HouseholdId('h-b'));
      expect(a.householdId, HouseholdId('h-a'));
      expect(b.householdId, HouseholdId('h-b'));
      expect(a.secretBytes, isNot(equals(b.secretBytes)));
      expect(a.secretBytes, hasLength(32));
    });

    test('[REQ-DOC-008] ciphertext of household A cannot be opened with household B key',
        () async {
      final keyA = HouseholdFileKey.generate(HouseholdId('h-a'));
      final keyB = HouseholdFileKey.generate(HouseholdId('h-b'));
      final cipher = HouseholdFileCipher();
      final sealed = await cipher.encrypt(
        key: keyA,
        plaintext: const [1, 2, 3, 4, 5],
      );
      expect(sealed, isNot(equals(const [1, 2, 3, 4, 5])));
      expect(
        () => cipher.decrypt(key: keyB, ciphertext: sealed),
        throwsA(isA<HouseholdFileDecryptException>()),
      );
      final opened = await cipher.decrypt(key: keyA, ciphertext: sealed);
      expect(opened, const [1, 2, 3, 4, 5]);
    });

    test('[REQ-DOC-008] server can decrypt for a signed-in member of that household',
        () async {
      final key = HouseholdFileKey.generate(HouseholdId('h1'));
      final cipher = HouseholdFileCipher();
      final sealed = await cipher.encrypt(key: key, plaintext: const [7, 8, 9]);
      final access = HouseholdFileAccess();
      final opened = await access.decryptForMember(
        key: key,
        ciphertext: sealed,
        memberHouseholdId: HouseholdId('h1'),
        signedIn: true,
      );
      expect(opened, const [7, 8, 9]);
      expect(
        () => access.decryptForMember(
          key: key,
          ciphertext: sealed,
          memberHouseholdId: HouseholdId('h2'),
          signedIn: true,
        ),
        throwsA(isA<HouseholdFileAccessDeniedException>()),
      );
    });

    test('[REQ-DOC-003] ZIP bytes are readable PDFs/photos', () async {
      final key = HouseholdFileKey.generate(HouseholdId('h1'));
      final cipher = HouseholdFileCipher();
      const pdf = [0x25, 0x50, 0x44, 0x46];
      final sealed = await cipher.encrypt(key: key, plaintext: pdf);
      final zipPlain = await cipher.decrypt(key: key, ciphertext: sealed);
      expect(zipPlain, pdf);
      expect(zipPlain, isNot(equals(sealed)));
    });

    test('[REQ-DOC-008] missing key without backup leaves store objects unreadable', () async {
      final cipher = HouseholdFileCipher();
      final key = HouseholdFileKey.generate(HouseholdId('h1'));
      final sealed = await cipher.encrypt(key: key, plaintext: const [1, 2]);
      expect(
        () => cipher.decrypt(key: null, ciphertext: sealed),
        throwsA(isA<HouseholdFileDecryptException>()),
      );
    });

    test('[REQ-DOC-008] no unencrypted spare copy of household files', () async {
      final store = MemoryObjectStore();
      final key = HouseholdFileKey.generate(HouseholdId('h1'));
      final cipher = HouseholdFileCipher();
      const plain = [10, 20, 30];
      final sealed = await cipher.encrypt(key: key, plaintext: plain);
      final objectKey = ObjectKey.forDocument(
        householdId: HouseholdId('h1'),
        documentId: DocumentId('d1'),
      );
      await store.put(objectKey, sealed);
      final stored = await store.get(objectKey);
      expect(stored, isNotNull);
      expect(stored, isNot(equals(plain)));
      expect(store.hasUnencryptedSpare, isFalse);
    });
  });
}
