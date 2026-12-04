my @a = map { ($_, $_ * 2) } 1..2; my %h = map { $_ => 1 } qw(a b); my @c = map { { n => $_ } } 1..2; my @d = map {; "$_" => 1 } 1..2; print "@a|", join(",", sort keys %h), "|$c[1]{n}|@d\n";
