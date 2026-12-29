use v5.42; no warnings;
our %k = (3,4); undef %k; print "k", join(",", %k), "\n";
