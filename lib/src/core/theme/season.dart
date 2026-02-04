enum Season {
  spring,
  summer,
  autumn,
  winter;

  static Season fromMonth(int month) {
    // Vietnam-friendly seasons:
    // - Spring: Feb-Apr
    // - Summer: May-Jul
    // - Autumn: Aug-Oct
    // - Winter: Nov-Jan
    if (month >= 2 && month <= 4) return Season.spring;
    if (month >= 5 && month <= 7) return Season.summer;
    if (month >= 8 && month <= 10) return Season.autumn;
    return Season.winter;
  }
}

