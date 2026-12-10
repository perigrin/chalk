my $s = 'ab cd'; for (split / /, $s) { s/^(.)/\u$1/; print "$_ " } print "$s\n";
