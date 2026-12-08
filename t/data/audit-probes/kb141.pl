my $f = $ENV{CHALK_NO_SUCH} // 1; my %h = (a => 1, b => 2); my @v = $f ? @h{qw(a b)} : (); print "@v\n";
