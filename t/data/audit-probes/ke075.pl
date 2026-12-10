our $Y = 'ab'; for my $e ($Y) { undef $e; print defined $Y ? "d " : "u " } print defined $Y ? "d\n" : "u\n";
