sub r { my $r = shift; return (@$r, push(@$r, 9)) } print join(",", r([1, 2])), "\n";
