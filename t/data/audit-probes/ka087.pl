my $h = { a => 1, b => 2, c => 3 }; my @v = @$h{qw(a c)}; my @w = $h->@{qw(b c)}; my %s; @s{qw(x y)} = (7, 8); print "@v @w $s{y}\n";
