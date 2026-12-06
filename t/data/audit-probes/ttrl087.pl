our $g = "a"; sub t { local $g = $g . "b"; $_[0] ? t($_[0] - 1) : $g } print t(2), $g, "\n";
