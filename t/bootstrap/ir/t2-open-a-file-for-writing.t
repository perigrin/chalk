# ABOUTME: open ">" and ">>" of a path through T2 -- a real file, made or emptied, or added to, printed
# ABOUTME: to and closed, or the open failing with $! set: how chalk's tests write the programs they run.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

# ($$ in each name: perl runs the program first, then chalk's build of it)
my $dir = Chalk::Test::Temp->dir;
for my $src (
    q{my $p = "D/a$$"; open my $fh, '>', $p or die "no: $!\n"; print $fh "hi\n"; print $fh "there\n"; close $fh; print -s $p, "\n"; open my $in, '<', $p or die; print while <$in>;},
    q{my $p = "D/b$$"; open my $fh, '>', $p or die; print $fh "long one\n"; close $fh; open my $g, '>', $p or die; print $g "s\n"; close $g; print -s $p, "\n";},
    q{my $p = "D/c$$"; open my $fh, '>>', $p or die; print $fh "one\n"; close $fh; open my $g, '>>', $p or die; print $g "two\n"; close $g; open my $in, '<', $p or die; print while <$in>;},
    q{my $p = "D/none/d$$"; if (open my $fh, '>', $p) { print "opened\n" } else { print "no: $!\n" }},
    q{my $p = "D/none/e$$"; if (open my $fh, '>>', $p) { print "opened\n" } else { print "no: $!\n" }},
    q{use v5.42; sub w ($p, $s) { open my $fh, '>', $p or die "no: $!"; my $r = print $fh $s; close $fh; return $r } my $p = "D/f$$"; print w($p, "text\n"), -s $p, "\n";},
    q{my $p = "D/g$$"; open my $fh, '>', $p or die; print $fh "x\n"; my $l = <$fh>; print defined $l ? "read\n" : "nothing\n"; close $fh;},
) { my $r = tap( ( $src =~ s/D/$dir/gr ) . "\n" ); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r; }

# A PATH HELD IN A VARIABLE may be a reference (perl's handle on a scalar) or
# undef (no such file): never a file named for it.
{
    my $r = tap(q{sub o { open my $fh, '>', $_[0] or return "no: $!"; "ok" } my %h; print o($h{x}), "\n";} . "\n");
    is $r->{verdict}, 'SAME', 'a variable holding undef' or diag $r->{why} // explain $r;
}
is tap("open my \$fh, '>', undef or die;\n")->{verdict}, 'REFUSED', 'a literal undef: refused';
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh qq{chdir '$dir'; }, q{sub o { open my $fh, '>', $_[0] or return "no"; "ok" } my $b = "q"; print o(\$b), "\n";};
    close $fh;
    my ( $v, $why ) = run_probe($pl)->@*;
    is $v, 'LOUD', 'a reference in a variable: stopped';
    like $why, qr{an open of a reference as a path}, '... by name';
}
opendir my $d, $dir or die $!;
is join( ',', grep { /SCALAR/ } readdir $d ), '', 'no file named for a reference';

done_testing;
