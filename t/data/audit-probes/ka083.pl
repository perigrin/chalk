use v5.36; sub fact($n) { $n <= 1 ? 1 : $n * fact($n - 1) } say fact($ENV{CHALK_NO_SUCH} // 6);
