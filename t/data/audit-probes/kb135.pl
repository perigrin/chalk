sub cnt { scalar @_ } my $z = $ENV{CHALK_NO_SUCH} // 0; print cnt($z || (), 1), cnt($z // 'n', 2), "\n";
