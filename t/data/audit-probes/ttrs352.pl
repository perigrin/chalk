eval { die "ab\n" }; chomp(my $e = $@); print "<$e>\n";
