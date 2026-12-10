sub ctx { wantarray ? (1, 2, 3) : 'one' } my @a; $a[0] = ctx(); my @b = (ctx())[1]; my $n = () = ctx(); print "$a[0] @b $n\n";
