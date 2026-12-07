my @a = (1, 2, 3); my $s = join(", ", map { $_ * 2 } @a) . "!"; print join("", "<", $s, ">"), "\n";
