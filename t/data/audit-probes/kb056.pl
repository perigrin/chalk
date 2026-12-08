my $d = $ENV{CHALK_NO_SUCH} // 0; my @a = (1, 2, 3); my @r = eval { map { 6 / ($_ - 2 + $d) } @a }; print scalar(@r), "|$@" =~ /division/ ? "div\n" : "no\n";
