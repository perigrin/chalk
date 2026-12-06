eval { undef->m }; print $@ =~ /undefined value/ ? "undef\n" : "other\n";
