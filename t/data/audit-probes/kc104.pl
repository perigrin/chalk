sub ctx { wantarray ? 'L' : defined(wantarray) ? 'S' : 'V' } my @a = ctx(); my $s = ctx(); my ($p) = ctx(); my %h; $h{k} = ctx(); print "$a[0]$s$p$h{k}\n";
