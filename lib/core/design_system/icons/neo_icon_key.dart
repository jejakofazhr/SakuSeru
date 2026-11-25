/// Canonical offline icon keys matching `docs/design.md` §6 and `docs/database.md`.
enum NeoIconKey {
  makan('ic_makan'),
  jajan('ic_jajan'),
  bensin('ic_bensin'),
  selfReward('ic_self_reward'),
  tabungan('ic_tabungan'),
  tagihan('ic_tagihan'),
  scanReceipt('ic_scan_receipt'),
  qrisImport('ic_qris_import'),
  splitBill('ic_split_bill'),
  aiSparkle('ic_ai_sparkle'),
  streakFlame('ic_streak_flame'),
  transferEnvelope('ic_transfer_envelope'),
  home('ic_home'),
  rekap('ic_rekap'),
  settings('ic_settings'),
  plus('ic_plus'),
  bolt('ic_bolt'),
  bell('ic_bell'),
  close('ic_close'),
  back('ic_back'),
  backspace('ic_backspace'),
  check('ic_check');

  final String storageKey;

  const NeoIconKey(this.storageKey);

  static NeoIconKey fromStorageKey(String key) {
    for (final value in NeoIconKey.values) {
      if (value.storageKey == key) return value;
    }
    return NeoIconKey.makan;
  }
}
