my $s = "hello world"; (my $t = $s) =~ s/(\w+)/\u$1/g; (my $u = $s) =~ s/(\w+) (\w+)/\U$1\E \L$2/; my $v = "\Uabc\E-\LDEF\E-\uxyz-\lXYZ"; print "$t|$u|$v\n";
