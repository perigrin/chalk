eval { die "a" . "b" . "\n" }; chomp(my $e = $@); print "<$e>\n";
