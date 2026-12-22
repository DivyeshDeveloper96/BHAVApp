import 'package:bhavapp/core/navigation/page_identifier.dart';
import 'package:get/get.dart';

class PageFactory {
  const PageFactory._();

  static final List<GetPage> getPages =
      PageIdentifier.values
          .map(
            (id) => GetPage(
              name: id.path,
              transition: Transition.rightToLeft,
              transitionDuration: const Duration(milliseconds: 300),
              page: () => PageIdentifier.getPage(id),
              binding: PageIdentifier.getBinding(id),
            ),
          )
          .toList();
}
