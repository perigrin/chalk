use feature 'current_sub'; my $f = sub { my $n = shift; $n <= 1 ? 1 : $n * __SUB__->($n - 1) }; print $f->(5), "\n";
