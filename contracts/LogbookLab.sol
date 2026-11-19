// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract LogbookLab {
    struct Peminjaman {
        string namaAlat;
        bool sudahDikembalikan;
        uint256 waktuPinjam;
        address peminjam;
        bool sudahDihapus;
    }

    Peminjaman[] private daftarPinjaman;

    event PinjamBaru(uint256 id, string namaAlat, address peminjam);
    event AlatDikembalikan(uint256 id);
    event AlatDiedit(uint256 id, string namaBaru);
    event AlatDihapus(uint256 id);

    function pinjamAlat(string memory _namaAlat) public {
        require(bytes(_namaAlat).length > 0, "Nama alat tidak boleh kosong");
        uint256 idBaru = daftarPinjaman.length;
        daftarPinjaman.push(
            Peminjaman({
                namaAlat: _namaAlat,
                sudahDikembalikan: false,
                waktuPinjam: block.timestamp,
                peminjam: msg.sender,
                sudahDihapus: false
            })
        );
        emit PinjamBaru(idBaru, _namaAlat, msg.sender);
    }

    function kembalikanAlat(uint256 _id) public {
        require(_id < daftarPinjaman.length, "ID tidak valid");
        Peminjaman storage item = daftarPinjaman[_id];
        require(!item.sudahDihapus, "Data sudah dihapus");
        require(!item.sudahDikembalikan, "Alat sudah dikembalikan");
        require(item.peminjam == msg.sender, "Bukan peminjam asli");

        item.sudahDikembalikan = true;
        emit AlatDikembalikan(_id);
    }

    function editNamaAlat(uint256 _id, string memory _namaBaru) public {
        require(_id < daftarPinjaman.length, "ID tidak valid");
        require(bytes(_namaBaru).length > 0, "Nama baru tidak boleh kosong");
        Peminjaman storage item = daftarPinjaman[_id];
        require(!item.sudahDihapus, "Data sudah dihapus");
        require(item.peminjam == msg.sender, "Bukan peminjam asli");

        item.namaAlat = _namaBaru;
        emit AlatDiedit(_id, _namaBaru);
    }

    function hapusPeminjaman(uint256 _id) public {
        require(_id < daftarPinjaman.length, "ID tidak valid");
        Peminjaman storage item = daftarPinjaman[_id];
        require(!item.sudahDihapus, "Data sudah dihapus");
        require(item.peminjam == msg.sender, "Bukan peminjam asli");

        item.sudahDihapus = true;
        emit AlatDihapus(_id);
    }

    function getSemuaPinjaman() public view returns (Peminjaman[] memory) {
        return daftarPinjaman;
    }
}