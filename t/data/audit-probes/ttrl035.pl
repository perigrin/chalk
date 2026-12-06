eval { die { code => 5 } }; print $@->{code}, ref($@), "\n";
