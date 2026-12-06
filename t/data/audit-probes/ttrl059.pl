"abc" =~ /(?<n>b)/; print "$+{n} ", scalar(keys %+), "\n";
