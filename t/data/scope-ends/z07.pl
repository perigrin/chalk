use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z07"; my $b = nf(); for my $i (1..3) { open(my $o, ">", $P) or next; next if $i == 1; if ($i == 2) { print $o "x"; next } print nf() - $b; last } print nf() - $b, "\n";
