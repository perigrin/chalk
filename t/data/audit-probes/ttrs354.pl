eval { die "ab\n" }; my $e = $@; chomp($e); print "<$e>", length($e), "\n";
