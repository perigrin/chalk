my @a; $a[1][0] = 'p'; $a[1][1] .= 'q'; print scalar(@a), defined $a[0] ? 'd' : 'u', " @{ $a[1] }\n";
