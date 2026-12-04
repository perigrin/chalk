my @t = (0, 0, 0, 1, 0, 100); my @d = localtime(0); my $ok = @d == 9 ? "nine" : "bad"; my $t1 = time; my $t2 = time; print $ok, $t2 >= $t1 ? "mono" : "back", length(scalar(@d)), "\n";
