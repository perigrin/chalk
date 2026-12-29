use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-fhz"; my $b = nf(); 
my $i = 0; while ($i < 3) { $i++; next if $i == 2; open(my $o, ">", $P) or last; print nf() - $b; last if $i == 3; } print nf() - $b, "\n";
