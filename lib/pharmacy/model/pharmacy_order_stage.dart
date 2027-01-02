/// `orders.status` once the pharmacy has finished: 4 ready, 5 driver
/// assigned, 6 driver at store, 7 picked up, 8 on the way. All of them stay
/// in the Ready tab until the order is delivered (9).
bool isReadyStage(int? status) => status != null && status >= 4 && status <= 8;

/// The rider has left with the order.
bool isPickedUpStage(int? status) => status == 7 || status == 8;

/// `prescriptions.status` of a request that ended without an order: "rejected"
/// (by the pharmacy, or the customer declined the quotation, or it expired) or
/// "cancelled" (withdrawn by the customer). Nothing can be done with it.
enum EndedPrescription { rejected, cancelled }

EndedPrescription? endedPrescription(String? status) =>
    switch (status?.trim().toLowerCase()) {
      'rejected' => EndedPrescription.rejected,
      'cancelled' => EndedPrescription.cancelled,
      _ => null,
    };
