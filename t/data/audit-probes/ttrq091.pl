sub outer { my $x = shift; sub inner { 42 } inner() + $x } print outer(1), inner(), "\n";
