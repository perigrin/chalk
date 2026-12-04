my $r = [1, 2]; sub r { return (@$r, ($r->[0] = 9)) } my @l = r(); print "@l\n";
