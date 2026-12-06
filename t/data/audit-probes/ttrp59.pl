use constant C => do { my $x = 2; $x * 3 }; BEGIN { print C, "\n" } print C + 1, "\n";
