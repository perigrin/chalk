use v5.42; no warnings;
our @k = (3); my $r = \@k; undef @k; print "k@$r\n"; push @k, 5; print "@$r\n"
