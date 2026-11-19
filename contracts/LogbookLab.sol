// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract LogbookLab {
    struct Peminjaman {
        string namaAlat;
        bool sudahDikembalikan;
        uint256 waktuPinjam;
        address peminjam;
    }

    Peminjaman[] private daftarPinjaman;

    event PinjamBaru(uint256 id, string namaAlat, address peminjam);
    event AlatDikembalikan(uint256 id, address pengembali);
    event AlatDiedit(uint256 id, string namaBaru, address pengedit);
    event AlatDihapus(uint256 id, address penghapus);

    // Fungsi bantu agar "ESP32" dan "esp32" terbaca sebagai alat yang sama
    function _toLower(string memory str) internal pure returns (string memory) {
        bytes memory bStr = bytes(str);
        bytes memory bLower = new bytes(bStr.length);
        for (uint256 i = 0; i < bStr.length; i++) {
            if ((uint8(bStr[i]) >= 65) && (uint8(bStr[i]) <= 90)) {
                bLower[i] = bytes1(uint8(bStr[i]) + 32);
            } else {
                bLower[i] = bStr[i];
            }
        }
        return string(bLower);
    }

    // 1. PINJAM ALAT (Dengan kunci anti-pinjam ganda)
    function pinjamAlat(string calldata _namaAlat) external {
        require(bytes(_namaAlat).length > 0, "Nama alat tidak boleh kosong");

        bytes32 targetHash = keccak256(bytes(_toLower(_namaAlat)));
        for (uint256 i = 0; i < daftarPinjaman.length; i++) {
            if (!daftarPinjaman[i].sudahDikembalikan) {
                bytes32 existingHash = keccak256(bytes(_toLower(daftarPinjaman[i].namaAlat)));
                require(targetHash != existingHash, "Gagal: Alat ini sedang dipinjam orang lain!");
            }
        }

        daftarPinjaman.push(Peminjaman(_namaAlat, false, block.timestamp, msg.sender));
        emit PinjamBaru(daftarPinjaman.length - 1, _namaAlat, msg.sender);
    }

    // 2. KEMBALIKAN ALAT (Hanya peminjam asli)
    function kembalikanAlat(uint256 _id) external {
        require(_id < daftarPinjaman.length, "Data peminjaman tidak ditemukan");
        require(!daftarPinjaman[_id].sudahDikembalikan, "Alat ini sudah dikembalikan");
        require(daftarPinjaman[_id].peminjam == msg.sender, "Gagal: Hanya peminjam asli yang bisa mengembalikan!");

        daftarPinjaman[_id].sudahDikembalikan = true;
        emit AlatDikembalikan(_id, msg.sender);
    }

    // 3. FITUR BONUS: EDIT NAMA ALAT (Hanya peminjam asli)
    function editNamaAlat(uint256 _id, string calldata _namaBaru) external {
        require(_id < daftarPinjaman.length, "Data peminjaman tidak ditemukan");
        require(daftarPinjaman[_id].peminjam == msg.sender, "Gagal: Hanya peminjam asli yang bisa mengedit!");
        require(bytes(_namaBaru).length > 0, "Nama alat baru tidak boleh kosong");

        // Pastikan nama baru tidak bentrok dengan alat lain yang sedang dipinjam
        if (!daftarPinjaman[_id].sudahDikembalikan) {
            bytes32 targetHash = keccak256(bytes(_toLower(_namaBaru)));
            for (uint256 i = 0; i < daftarPinjaman.length; i++) {
                if (i != _id && !daftarPinjaman[i].sudahDikembalikan) {
                    bytes32 existingHash = keccak256(bytes(_toLower(daftarPinjaman[i].namaAlat)));
                    require(targetHash != existingHash, "Gagal: Nama alat tersebut sedang dipinjam!");
                }
            }
        }

        daftarPinjaman[_id].namaAlat = _namaBaru;
        emit AlatDiedit(_id, _namaBaru, msg.sender);
    }

    // 4. FITUR BONUS: HAPUS RIWAYAT PEMINJAMAN (Hanya peminjam asli)
    function hapusPeminjaman(uint256 _id) external {
        require(_id < daftarPinjaman.length, "Data peminjaman tidak ditemukan");
        require(daftarPinjaman[_id].peminjam == msg.sender, "Gagal: Hanya peminjam asli yang bisa menghapus!");

        // Geser elemen array agar urutan ID tetap rapat tanpa data kosong
        for (uint256 i = _id; i < daftarPinjaman.length - 1; i++) {
            daftarPinjaman[i] = daftarPinjaman[i + 1];
        }
        daftarPinjaman.pop();

        emit AlatDihapus(_id, msg.sender);
    }

    // 5. AMBIL SEMUA DATA
    function getSemuaPinjaman() external view returns (Peminjaman[] memory) {
        return daftarPinjaman;
    }
}