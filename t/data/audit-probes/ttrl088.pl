our $g = 0; sub t { local $g = $g + 1; return $g if $_[0] == 0; t($_[0] - 1) } print t(3), $g, "\n";
