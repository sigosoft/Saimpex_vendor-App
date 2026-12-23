/// `orders.status` once the pharmacy has finished: 4 ready, 5 driver
/// assigned, 6 driver at store, 7 picked up, 8 on the way. All of them stay
/// in the Ready tab until the order is delivered (9).
bool isReadyStage(int? status) => status != null && status >= 4 && status <= 8;

/// The rider has left with the order.
bool isPickedUpStage(int? status) => status == 7 || status == 8;
