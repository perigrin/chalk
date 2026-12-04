use v5.38; sub in($lo, $x, $hi) { $lo <= $x <= $hi } say join ",", map { in(1, $_, 3) ? 1 : 0 } 0..4;
