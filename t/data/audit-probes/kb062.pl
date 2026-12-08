eval { die { code => 42 } }; print $@->{code}, "\n";
