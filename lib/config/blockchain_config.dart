class BlockchainConfig {
  static const String rpcUrl = 'https://ethereum-sepolia-rpc.publicnode.com';
  static const String privateKey =
      '';
  static const String contractAddress =
      '0x22B568A55cf69AC8448E4f257F1476de33cebeaC';

  static const String contractName = 'LogbookLab';
  static const int chainId = 11155111; // Sepolia Testnet

  static const String contractAbi = '''
  [
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        }
      ],
      "name": "AlatDihapus",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "string",
          "name": "namaBaru",
          "type": "string"
        }
      ],
      "name": "AlatDiedit",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        }
      ],
      "name": "AlatDikembalikan",
      "type": "event"
    },
    {
      "anonymous": false,
      "inputs": [
        {
          "indexed": false,
          "internalType": "uint256",
          "name": "id",
          "type": "uint256"
        },
        {
          "indexed": false,
          "internalType": "string",
          "name": "namaAlat",
          "type": "string"
        },
        {
          "indexed": false,
          "internalType": "address",
          "name": "peminjam",
          "type": "address"
        }
      ],
      "name": "PinjamBaru",
      "type": "event"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "_id",
          "type": "uint256"
        },
        {
          "internalType": "string",
          "name": "_namaBaru",
          "type": "string"
        }
      ],
      "name": "editNamaAlat",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [],
      "name": "getSemuaPinjaman",
      "outputs": [
        {
          "components": [
            {
              "internalType": "string",
              "name": "namaAlat",
              "type": "string"
            },
            {
              "internalType": "bool",
              "name": "sudahDikembalikan",
              "type": "bool"
            },
            {
              "internalType": "uint256",
              "name": "waktuPinjam",
              "type": "uint256"
            },
            {
              "internalType": "address",
              "name": "peminjam",
              "type": "address"
            },
            {
              "internalType": "bool",
              "name": "sudahDihapus",
              "type": "bool"
            }
          ],
          "internalType": "struct LogbookLab.Peminjaman[]",
          "name": "",
          "type": "tuple[]"
        }
      ],
      "stateMutability": "view",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "_id",
          "type": "uint256"
        }
      ],
      "name": "hapusPeminjaman",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "uint256",
          "name": "_id",
          "type": "uint256"
        }
      ],
      "name": "kembalikanAlat",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    },
    {
      "inputs": [
        {
          "internalType": "string",
          "name": "_namaAlat",
          "type": "string"
        }
      ],
      "name": "pinjamAlat",
      "outputs": [],
      "stateMutability": "nonpayable",
      "type": "function"
    }
  ]
  ''';
}