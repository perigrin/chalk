sub set { $_[0] = 9 } my $v = eval { set(1); 1 }; print $v ? "v" : "died", "\n";
