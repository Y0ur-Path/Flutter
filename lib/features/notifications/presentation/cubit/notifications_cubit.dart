import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum NotificationType { offer, update, promo, system, rating }
enum NotificationFilter { all, offers, updates, promos }

class NotificationItem extends Equatable {
  const NotificationItem({
    required this.id,
    required this.titleAr,
    required this.bodyAr,
    required this.timeLabelAr,
    required this.type,
    this.unread = true,
    this.promoCode,
    this.actionRoute,
  });

  final String id;
  final String titleAr;
  final String bodyAr;
  final String timeLabelAr;
  final NotificationType type;
  final bool unread;
  final String? promoCode;
  final String? actionRoute;

  NotificationItem copyWith({bool? unread}) => NotificationItem(
        id: id,
        titleAr: titleAr,
        bodyAr: bodyAr,
        timeLabelAr: timeLabelAr,
        type: type,
        unread: unread ?? this.unread,
        promoCode: promoCode,
        actionRoute: actionRoute,
      );

  @override
  List<Object?> get props => [id, unread];
}

class NotificationsState extends Equatable {
  const NotificationsState({
    this.items = const [],
    this.filter = NotificationFilter.all,
  });

  final List<NotificationItem> items;
  final NotificationFilter filter;

  int get unreadCount => items.where((i) => i.unread).length;

  List<NotificationItem> get filtered => switch (filter) {
        NotificationFilter.all => items,
        NotificationFilter.offers => items.where((i) => i.type == NotificationType.offer).toList(),
        NotificationFilter.updates =>
          items.where((i) => i.type == NotificationType.update || i.type == NotificationType.system).toList(),
        NotificationFilter.promos => items.where((i) => i.type == NotificationType.promo).toList(),
      };

  NotificationsState copyWith({List<NotificationItem>? items, NotificationFilter? filter}) =>
      NotificationsState(items: items ?? this.items, filter: filter ?? this.filter);

  @override
  List<Object?> get props => [items, filter];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit()
      : super(const NotificationsState(items: [
          NotificationItem(
            id: 'n-1',
            titleAr: 'عرض سعر جديد لإصلاح البنشر',
            bodyAr: 'تلقيت عرضاً جديداً من ورشة النور لإصلاح البنشر بسعر 100 ج.م',
            timeLabelAr: 'منذ 12 دقيقة',
            type: NotificationType.offer,
            unread: true,
            actionRoute: '/offers/list/%23TQ-8842',
          ),
          NotificationItem(
            id: 'n-2',
            titleAr: 'تحديث مسار ونش الإنقاذ',
            bodyAr: 'كابتن محمود في الطريق إلى موقعك بالشروق، الوصول المتوقع خلال 8 دقائق.',
            timeLabelAr: 'منذ 35 دقيقة',
            type: NotificationType.update,
            unread: true,
            actionRoute: '/order/%23TQ-8842/track',
          ),
          NotificationItem(
            id: 'n-3',
            titleAr: 'تنبيه طوارئ: جاهزية الطريق',
            bodyAr: 'تم تفعيل خط الإنقاذ السريع لطريق السويس ومداخل مدينة الشروق بنجاح.',
            timeLabelAr: 'منذ ساعتين',
            type: NotificationType.system,
            unread: true,
          ),
          NotificationItem(
            id: 'n-4',
            titleAr: 'عروض نهاية الأسبوع',
            bodyAr: 'وفر 20% على غسيل وصيانة سيارتك هذا الأسبوع داخل الشروق.',
            timeLabelAr: 'أمس',
            type: NotificationType.promo,
            unread: false,
            promoCode: 'SHOUROUK20',
          ),
          NotificationItem(
            id: 'n-5',
            titleAr: 'اكتمال طلب الإنقاذ بنجاح',
            bodyAr: 'تم إتمام طلب ونش الإنقاذ بنجاح على طريق السويس، وتوثيق التقييم.',
            timeLabelAr: 'قبل 3 أيام',
            type: NotificationType.update,
            unread: false,
          ),
          NotificationItem(
            id: 'n-6',
            titleAr: 'تقييم الخدمة',
            bodyAr: 'رأيك يهمنا! يرجى تقييم تجربتك الأخيرة مع فني الإطارات المعتمد.',
            timeLabelAr: 'قبل 5 أيام',
            type: NotificationType.rating,
            unread: false,
            actionRoute: '/order/%23TQ-8842/rate',
          ),
        ]));

  void setFilter(NotificationFilter f) => emit(state.copyWith(filter: f));

  void markRead(String id) {
    final updated = state.items.map((n) => n.id == id ? n.copyWith(unread: false) : n).toList();
    emit(state.copyWith(items: updated));
  }

  void markAllRead() {
    emit(state.copyWith(items: state.items.map((n) => n.copyWith(unread: false)).toList()));
  }

  void clearRead() {
    emit(state.copyWith(items: state.items.where((n) => n.unread).toList()));
  }
}
