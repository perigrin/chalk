my $s = "abc"; print scalar reverse($s), " ", scalar reverse("ab", "cd"), " ", join(",", reverse("ab", "cd")), " ", reverse($s) . "", " ", lc reverse("AB"), " ", scalar(reverse 123), "\n";
