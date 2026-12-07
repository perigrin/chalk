sub ctx { return wantarray ? (1, 2, 3) : "one" } my @l = ctx(); my $s = ctx(); print scalar(@l), " $s ", scalar(ctx()), "\n";
