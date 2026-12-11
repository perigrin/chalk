my $s = "\xe9"; utf8::upgrade($s); print utf8::is_utf8($s) ? 1 : 0, length($s), "\n";
