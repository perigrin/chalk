our $depth = 0; sub r { my $n = shift; local $depth = $depth + 1; return $n ? r($n - 1) : $depth } print r(3), $depth, "\n";
