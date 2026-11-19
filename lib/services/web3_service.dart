import 'package:http/http.dart';
import 'package:wallet/wallet.dart';
import 'package:web3dart/web3dart.dart';
import '../config/blockchain_config.dart';
import '../models/peminjaman_model.dart';

class Web3Service {
  Web3Client? _client;
  EthPrivateKey? _credentials;
  DeployedContract? _contract;

  String walletAddress = '';

  Future<void> initWeb3() async {
    _client = Web3Client(BlockchainConfig.rpcUrl, Client());
    _credentials = EthPrivateKey.fromHex(BlockchainConfig.privateKey);
    walletAddress = _credentials!.address.toString();

    final abi = ContractAbi.fromJson(
      BlockchainConfig.contractAbi,
      BlockchainConfig.contractName,
    );
    final address = EthereumAddress.fromHex(BlockchainConfig.contractAddress);
    _contract = DeployedContract(abi, address);
  }

  Future<List<Peminjaman>> getSemuaPinjaman() async {
    if (_client == null || _contract == null) {
      throw Exception('Web3 belum terinisialisasi');
    }
    final function = _contract!.function('getSemuaPinjaman');
    final result = await _client!.call(
      contract: _contract!,
      function: function,
      params: [],
    );

    final List<dynamic> rawList = result.first as List<dynamic>;
    return rawList.map((item) {
      final row = item as List<dynamic>;
      return Peminjaman(
        namaAlat: row[0].toString(),
        sudahDikembalikan: row[1] as bool,
        waktuPinjam: row[2] as BigInt,
        peminjam: row[3].toString(),
        sudahDihapus: row[4] as bool,
      );
    }).toList();
  }

  Future<String> pinjamAlat(String namaAlat) async {
    final function = _contract!.function('pinjamAlat');
    return await _client!.sendTransaction(
      _credentials!,
      Transaction.callContract(
        contract: _contract!,
        function: function,
        parameters: [namaAlat],
      ),
      chainId: BlockchainConfig.chainId,
    );
  }

  Future<String> kembalikanAlat(int id) async {
    final function = _contract!.function('kembalikanAlat');
    return await _client!.sendTransaction(
      _credentials!,
      Transaction.callContract(
        contract: _contract!,
        function: function,
        parameters: [BigInt.from(id)],
      ),
      chainId: BlockchainConfig.chainId,
    );
  }

  Future<String> editNamaAlat(int id, String namaBaru) async {
    final function = _contract!.function('editNamaAlat');
    return await _client!.sendTransaction(
      _credentials!,
      Transaction.callContract(
        contract: _contract!,
        function: function,
        parameters: [BigInt.from(id), namaBaru],
      ),
      chainId: BlockchainConfig.chainId,
    );
  }

  Future<String> hapusPeminjaman(int id) async {
    final function = _contract!.function('hapusPeminjaman');
    return await _client!.sendTransaction(
      _credentials!,
      Transaction.callContract(
        contract: _contract!,
        function: function,
        parameters: [BigInt.from(id)],
      ),
      chainId: BlockchainConfig.chainId,
    );
  }
}