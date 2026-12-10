my @st; for my $t (qw(a b c)) { push @st, { name => $t, kids => [] }; push @{ $st[0]{kids} }, $t if @st > 1 } print scalar(@st), " @{ $st[0]{kids} }\n";
