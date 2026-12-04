my %h = (a=>1); my $s = join ",", map { $_ // "u" } %h, do { $h{a} = 9; "d" }; print "$s\n";
