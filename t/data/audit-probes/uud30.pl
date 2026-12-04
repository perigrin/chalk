my %h = (a=>1); my $r = \$h{a}; my $s = join ",", map { $_ // "u" } delete($h{a}), do { $$r = 9; "d" }; print "$s\n";
