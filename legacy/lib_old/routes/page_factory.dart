import 'package:bhavapp/routes/page_identifier.dart';
import 'package:get/get.dart';

class PageFactory {
  static final getPages =
      PageIdentifier.values.map((id) => GetPage(
        name: id.name,
        transition: Transition.rightToLeft,
        page: () => PageIdentifier.getPage(id),
      )).toList();
}
