package O { sub new { bless { n => 1 }, shift } } my $o = O->new; (my $n = $o->{n}) += 5; print "$n $o->{n}\n";
