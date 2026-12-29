use v5.42; no warnings;
use feature 'class'; class G { field $n :param; method n { $n } } my ($x, $y) = (G->new(n => 1), G->new(n => 2)); ($x, $y) = ($y, $x); print $x->n, $y->n, "\n";
