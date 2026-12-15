# ABOUTME: Loaded with -M into the perl run of a t/ file: at the very end, prints on STDERR how many
# ABOUTME: modules the run loaded and their files (the self-host ratchet's count and wire-cache key).
package Chalk::CodeGen::Harness::SelfHost::IncCount;

# Loads nothing itself (each module it loaded would count); this END is the
# first one compiled, so it runs last and sees run-time requires too.
END {
    my @m = sort grep { $_ ne 'Chalk/CodeGen/Harness/SelfHost/IncCount.pm' } keys %INC;
    print STDERR "\nSELFHOST-INC\t", scalar(@m), map( { "\t" . ( $INC{$_} // '' ) } @m ), "\n";
}
1;
