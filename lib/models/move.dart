///可移动步
///
///- [from]：来源
///- [to]：目标
///- [quantity]：倒水数量
///- [source]：分数
class Move {
  int from;
  int to;
  int quantity;
  int source;
  Move(this.from, this.to, [this.quantity = 1, this.source = 0]);
}

///输出Move
void printMove(Move move) {
  print("${move.from + 1}倒${move.to + 1},${move.quantity}格,${move.source}分");
}
