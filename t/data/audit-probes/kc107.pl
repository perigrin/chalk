sub ctx { wantarray ? 'L' : 'S' } my $x = "@{[ ctx() ]}" . ctx(); my @l = (ctx(), scalar(ctx())); print "$x @l\n";
