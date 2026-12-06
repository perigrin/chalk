print "inc: ", join(",", map { my $s = $_; ++$s } "a", "z", "Az", "zz", "a9", "Zz", "9"), "\n";
