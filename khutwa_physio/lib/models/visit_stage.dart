/// Every booking status the product has (see "Booking statuses").
enum VisitStage { pending, confirmed, onTheWay, arrived, inSession, completed, cancelled, declined, expired, unfilled }

VisitStage visitStageFromBackend(String status) => switch (status) {
      'PENDING' => VisitStage.pending,
      'CONFIRMED' => VisitStage.confirmed,
      'EN_ROUTE' => VisitStage.onTheWay,
      'ARRIVED' => VisitStage.arrived,
      'IN_SESSION' => VisitStage.inSession,
      'DONE' => VisitStage.completed,
      'CANCELLED' => VisitStage.cancelled,
      'DECLINED' => VisitStage.declined,
      'EXPIRED' => VisitStage.expired,
      _ => VisitStage.confirmed,
    };

String visitStageLabel(VisitStage s, bool ar) => switch (s) {
      VisitStage.pending => ar ? 'بانتظار التأكيد' : 'Pending',
      VisitStage.confirmed => ar ? 'مؤكد' : 'Confirmed',
      VisitStage.onTheWay => ar ? 'في الطريق' : 'On the way',
      VisitStage.arrived => ar ? 'وصل' : 'Arrived',
      VisitStage.inSession => ar ? 'الجلسة جارية' : 'In session',
      VisitStage.completed => ar ? 'مكتملة' : 'Completed',
      VisitStage.cancelled => ar ? 'ملغاة' : 'Cancelled',
      VisitStage.declined => ar ? 'مرفوض' : 'Declined',
      VisitStage.expired => ar ? 'منتهي' : 'Expired',
      VisitStage.unfilled => ar ? 'لم يُلبَّ' : 'Unfilled',
    };
