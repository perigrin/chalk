@ARGV = qw(-v x); my %o; while (@ARGV && $ARGV[0] =~ /^-(\w)/) { $o{$1} = 1; shift } print join(",", keys %o), "@ARGV\n";
