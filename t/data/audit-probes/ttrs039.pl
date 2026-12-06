my $r = \"a"; my $v = eval { $$r .= "b"; 1 }; print $v ? "v" : "died", "\n";
