import 'package:apay/model/payment.dart';

class HomeController {
  List<ActivityModel> activities = [
    ActivityModel(name: "Mike Rine", time: "2 hours ago", amount: "+\$250", isIncome: true, icon: "M"),
    ActivityModel(name: "Google Drive", time: "Yesterday", amount: "-\$138.5", isIncome: false, icon: "G"),
    ActivityModel(name: "Casey Smith", time: "1 week ago", amount: "+\$531", isIncome: true, icon: "C"),
    ActivityModel(name: "Apple Store", time: "February 24,2022", amount: "-\$138.5", isIncome: false, icon: "A"),
  ];
}