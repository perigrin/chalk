my %h = (a=>1,b=>2); my %c = %h; $c{a} = 9; my $r = \%h; $r->{b} = 8; my %d = (%h, %c); my %i = reverse %h; my @p = %h{"a"}; print "$h{a}$h{b}$c{a}$c{b}$d{a}$d{b}$i{1}@p\n";
