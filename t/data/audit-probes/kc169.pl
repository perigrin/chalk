package O { sub new { bless { n => 'ab' }, shift } } my $o = O->new; (my $n = $o->{n}) .= 'z'; print "$n $o->{n}\n";
