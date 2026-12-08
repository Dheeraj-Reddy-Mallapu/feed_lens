class ClassificationResult {
  const ClassificationResult({
    required this.relevanceScore,
    required this.syllabusTags,
    required this.isNoiseDemoted,
  });

  final int relevanceScore;
  final List<String> syllabusTags;
  final bool isNoiseDemoted;
}

class RuleClassifier {
  static final List<RegExp> _globalNoisePatterns = [
    RegExp(
      r'\b(sensex|nifty|multibagger|intraday|target price|ipo gmp|q[1-4]\s*(net\s*)?(profit|results)|share price|shares rally|shares jump|stock picks)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(bollywood|box office|bigg boss|celebrity|horoscope|astrology|zodiac|viral video|trailer review|ott release)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(ipl auction|dream11|fantasy xi|ball-by-ball)\b',
      caseSensitive: false,
    ),
  ];

  static final Map<String, List<RegExp>> _pillarPatterns = {
    'Polity & Law': [
      RegExp(
        r'\b(supreme court|high court|constitution|constitutional|amendment|parliament|lok sabha|rajya sabha|ordinance|governor|election commission|collegium|fundamental right|article \d+|bill)\b',
        caseSensitive: false,
      ),
    ],
    'Economy & RBI': [
      RegExp(
        r'\b(rbi|reserve bank|mpc|repo rate|inflation|cpi|wpi|fiscal deficit|gdp|budget|gst|sebi|fema|monetary policy|imf|world bank|wto|current account|forex)\b',
        caseSensitive: false,
      ),
    ],
    'Banking & Fintech': [
      RegExp(
        r'\b(nbfc|upi|cbdc|digital rupee|basel|npa|credit growth|psu bank|public sector bank|priority sector|nabard|sidbi|irdai|pfrda|mou|financial inclusion|pmjdy|mudra|kyc)\b',
        caseSensitive: false,
      ),
    ],
    'IR & Summits': [
      RegExp(
        r'\b(bilateral|multilateral|g20|g7|brics|sco|asean|quad|united nations|unsc|summit|foreign ministry|mea|treaty|diplomatic|indo-pacific)\b',
        caseSensitive: false,
      ),
    ],
    'Environment & Ecology': [
      RegExp(
        r'\b(climate change|cop\d+|ipcc|ramsar|wetland|tiger reserve|national park|wildlife|biodiversity|iucn|carbon|emissions|renewable|solar|glacier|monsoon)\b',
        caseSensitive: false,
      ),
    ],
    'Sci-Tech & Space': [
      RegExp(
        r'\b(isro|drdo|satellite|pslv|gslv|gaganyaan|chandrayaan|aditya|quantum|semiconductor|artificial intelligence|biotech|crispr|vaccine|genome)\b',
        caseSensitive: false,
      ),
    ],
    'Schemes & Governance': [
      RegExp(
        r'\b(cabinet approves|yojana|mission|scheme|niti aayog|pib|ministry|welfare|msp|digital india|pm-|pradhan mantri)\b',
        caseSensitive: false,
      ),
    ],
    'Awards & Defence': [
      RegExp(
        r'\b(padma|nobel|booker|bharat ratna|award|exercise|naval|air force|missile|submarine|appointed|chairman|chief justice|cag)\b',
        caseSensitive: false,
      ),
    ],
    'Sports & Events': [
      RegExp(
        r'\b(olympic|asian games|commonwealth|world cup|grand slam|wimbledon|chess|badminton|athletics|gold medal|asian championship)\b',
        caseSensitive: false,
      ),
    ],
  };

  static final Map<String, List<RegExp>> _examBoosters = {
    'upsc_cse': [
      RegExp(
        r'\b(editorial|explained|supreme court|constitution|bill|committee|commission|pib|cabinet|climate|ramsar|wto|unsc|fed|fiscal|report|index)\b',
        caseSensitive: false,
      ),
    ],
    'bank_exams': [
      RegExp(
        r'\b(rbi|mpc|repo|sebi|nabard|irdai|pfrda|nbfc|upi|cbdc|gdp|imf|world bank|adb|mou|loan|credit|banking|inflation|editorial|forex)\b',
        caseSensitive: false,
      ),
    ],
    'ssc_exams': [
      RegExp(
        r'\b(award|padma|nobel|booker|appointed|chairman|ceo|governor|chief minister|isro|drdo|exercise|gi tag|ramsar|olympic|medal|summit|host|theme|first indian)\b',
        caseSensitive: false,
      ),
    ],
    'state_pcs': [
      RegExp(
        r'\b(state|governor|chief minister|high court|panchayat|municipality|bill|scheme|yojana|census|tribal|agriculture|msp|irrigation|pib)\b',
        caseSensitive: false,
      ),
    ],
    'defence_exams': [
      RegExp(
        r'\b(army|navy|air force|drdo|isro|missile|submarine|aircraft|exercise|border|lac|indo-pacific|quad|nato|unsc|geopolitics|defence|security)\b',
        caseSensitive: false,
      ),
    ],
    'citizen_india': [
      RegExp(
        r'\b(supreme court|constitution|rights|consumer|rbi|tax|upi|cyber|scam|climate|health|public transport|education|parliament|bill|olympic|medal|chess)\b',
        caseSensitive: false,
      ),
    ],
  };

  ClassificationResult classify({
    required String examId,
    required String title,
    required String summary,
    required int sourcePriorityWeight,
    required List<String> sourceDefaultTags,
  }) {
    final haystack = '$title $summary';

    var isNoise = false;
    for (final pattern in _globalNoisePatterns) {
      if (pattern.hasMatch(haystack)) {
        isNoise = true;
        break;
      }
    }

    // For SSC, opinion/editorial without factual triggers has slightly lower yield
    // unless it's specifically tagged for English/Vocab.
    final matchedTags = <String>{...sourceDefaultTags};
    for (final entry in _pillarPatterns.entries) {
      if (entry.value.any((rx) => rx.hasMatch(haystack))) {
        matchedTags.add(entry.key);
      }
    }

    var score = (sourcePriorityWeight * 0.65).round();
    final boosters = _examBoosters[examId] ?? const [];
    var boosterHits = 0;
    for (final rx in boosters) {
      boosterHits += rx.allMatches(haystack).length;
    }

    score += (boosterHits * 7).clamp(0, 30);
    if (matchedTags.length >= 2) {
      score += 8;
    }

    if (isNoise) {
      score = (score - 45).clamp(5, 45);
    }

    return ClassificationResult(
      relevanceScore: score.clamp(0, 100),
      syllabusTags: matchedTags.take(4).toList(),
      isNoiseDemoted: isNoise,
    );
  }
}
