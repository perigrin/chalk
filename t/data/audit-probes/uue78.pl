my @a = (1, 2); my $s = sprintf("%s-%s", @a); my $t = sprintf("%d items", scalar(@a)); my $u = sprintf "%s", @a; my $f = "%s+%s"; my $v = sprintf($f, @a); print "$s|$t|$u|$v\n";
