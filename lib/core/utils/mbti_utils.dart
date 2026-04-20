class MbtiUtils {
  static const Map<String, String> mbtiCodeMap = {
    "ISTJ": "xnhiklopkd",
    "ISFJ": "bfghjrtyui",
    "INFJ": "mplokijunh",
    "INTJ": "vfrtghjuik",
    "ISTP": "cdewsxzaqv",
    "ISFP": "bgtyhnmjuik",
    "INFP": "aqswdexfrgt",
    "INTP": "plmoknijbhu",
    "ESTP": "zxcvbnmaskl",
    "ESFP": "poiuytrewqa",
    "ENFP": "azerty12345",
    "ENTP": "mnbvcxzlkjh",
    "ESTJ": "qwertyuiop1",
    "ESFJ": "asdfghjklm2",
    "ENFJ": "zxcvbnm1234",
    "ENTJ": "plokmijnuhb",
  };

  static String getCode(String mbtiType) {
    return mbtiCodeMap[mbtiType] ?? "unknown";
  }
}
