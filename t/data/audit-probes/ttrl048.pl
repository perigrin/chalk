eval { die }; print $@ =~ /^Died/ ? "Died\n" : "other\n";
