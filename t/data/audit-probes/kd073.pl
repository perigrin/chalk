my %h = (a => 'x', b => 'y'); my @l = @h{qw(a b)}; $_ .= 'z' for @l; print "@l $h{a}$h{b}\n";
