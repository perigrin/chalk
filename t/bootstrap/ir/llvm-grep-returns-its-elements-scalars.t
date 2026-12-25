# ABOUTME: grep returns its elements' scalars: B::SoN's grep collector appends each kept element's
# ABOUTME: place, and chalk appends its cell. Perl's answer. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Found compiling chalk's lib/ (50 subs refused "a grep whose block writes
# $_"): perl's grep returns the element scalars, so a store into one after
# the walk read it is seen -- `px qx | px qx`, and `7,2` where a callee
# stores into $a[0] while grep walks $a[1].
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{package O; sub new { bless {v=>$_[1]}, $_[0] } sub keep { ${$main::r} = O->new(7) if $_[0]{v} == 2; 1 } }
      . q{package main; my @a = (O->new(1), O->new(2)); our $r = \$a[0]; my $m = "keep"; }
      . q{my @g = grep { $_->$m() } @a; print join(",", map { $_->{v} } @g), "\n";},
    q{my @a = ("p", "q"); my @g = grep { $_ .= "x"; 1 } @a; print "@g | @a\n";},
    q{package O; sub new { bless {v=>$_[1]}, $_[0] } sub ok { $_[0]{v} > 1 } }
      . q{package M; sub classes { (O->new(1), O->new(2), O->new(3)) } }
      . q{package main; my $mop = bless {}, 'M'; my $m = "ok"; }
      . q{my @g = grep { $_->$m() } $mop->classes; print scalar(@g), " ", join(",", map { $_->{v} } @g), "\n";},
    q{my @a = (1, 2, 3, 4); my @g = grep { $_ % 2 } @a; print "@g\n";},
    q{my @a = (1, 2); my @g = grep { $a[0] = 9 if $_ == 2; 1 } @a; print "@g\n";},
    q{my @a = (1, 2, 3); my $n = grep { $_ > 1 } @a; print "$n\n";},
    # (the re-audit's class F, refused by name until the collector kept places)
    q{my @a=(1,2,3); my @g = grep { $_ *= 2 } @a; print "@a|@g\n";},
    q{my @a=(1,2,3); my @b = grep { $_-- > 1 } @a; print "@a|@b\n";},
    q{my @a=(1,2,3); my ($f) = grep { $_++ } @a; print "$f @a\n";},
    q{my @a=(1,2,3); my @g = map { $_ } grep { $_-- > 1 } @a; print "@g\n";},
    q{my @a=("a1","b2"); my @g = grep { s/\d// } @a; print "@a|@g\n";},
    q{my @a=(1,2,3); sub w { $_[0]*=2; 1 } my @g = grep { w($_) } @a; print "@a|@g\n";},
    q{package O; sub new{bless{},shift} sub w { $_[1]*=2; 1 } package main; my $o=O->new; my @a=(1,2,3); my @g = grep { $o->w($_) } @a; print "@a|@g\n";},
    q{package O; sub z { $_[0] = 0; 1 } package main; my @a=(bless({},"O")); my @g = grep { $_->z } @a; print scalar(@g), " $a[0]\n";},
    # (the gates' probes: an array assigned grep's list holds copies, not
    # the aliases -- xxb11, zpa71)
    # (a call's list, $_ handed to a sub that writes it: the copy's cell,
    # the argument's -- kf306)
    q{sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } my @o = grep { g($_); 1 } f(); print "[@o]\n";},
    q{sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } my @o = grep { g($_); print "<$_>"; 1 } f(); print "[@o]\n";},
    q{my @a=(1,2,3); my @b = grep { $_++ > 1 } @a; $b[0] = 99; print "@a|@b\n";},
    q{my @a=(1,2); my @b=grep { $_ *= 2; 1 } @a; $b[0]=0; print "@a|@b\n";},
    q{my @a=(1,2); my @b = grep { $_ *= 3; 1 } @a; $a[0]=7; print "@a|@b\n";},
    # (a list of subs' results stored into through $_: leavesub's copies, one
    # array the store and the kept places reach -- ke186, sub_copies)
    q{sub f { return (' ab', ' cd') } my @o = grep { s/^\s+//; 1 } f(); print "[@o]\n";},
    # (the result read, and pushed to, by a closure)
    q{my @a=(1,2); my @g = grep { $_ .= "y"; 1 } @a; my $f = sub { "@g" }; print $f->(), "\n"; $a[0] = "z"; print $f->(), "@a\n"; push @g, 3; my $h = sub { push @g, 4; scalar @g }; print $h->(), "@g\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

# Refused by another name, never a wrong answer: a chop of an element
# (B::SoN).
for my $src (
    q{my @a=("ab","cd"); my @g = grep { chop } @a; print "@a|@g\n";},
    # (a list of `my` scalars whose block writes $_: B::SoN)
    q{my ($x, $y) = (1, 2); my @o = grep { $_ .= "!"; 1 } ($x, $y); print "$x $y @o\n";},
    q{sub g { $_[0] .= "!" } my ($x, $y) = (1, 2); my @o = grep { g($_); 1 } ($x, $y); print "$x $y @o\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'REFUSED', "refused by name: $src" ) or diag $why;
}

done_testing;
