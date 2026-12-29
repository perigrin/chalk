use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-fhz"; my $b = nf(); 
my $k; for my $i (1..3) { open(my $o, ">", "$P$i"); $k = $o if $i == 2; print nf() - $b; } print nf() - $b; print $k "hi"; close $k; print nf() - $b, "\n"; for my $i (1..3) { open(my $r, "<", "$P$i"); print "$i:", <$r>, "\n"; }
