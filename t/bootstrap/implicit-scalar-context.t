# ABOUTME: Guards implicit scalar context on an aggregate (my $n = @a, 019f300f).
# ABOUTME: Assigning an array to a scalar imposes scalar context -> the count, not the ArrayRef.

use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

use Chalk::IR::Loader;
use Chalk::Target::LLVM;
use Chalk::IR::NodeFactory;

# Append a Print of the returned value onto the graph's EXISTING control chain,
# after the last effect, and return Undef instead: a program's observable
# contract is what it prints. The brackets separate "printed the empty string"
# from "printed nothing at all".
sub print_program ($ret) {
    my $val  = $ret->inputs->[0];
    my $repr = $val->stamp_name || 'Int';
    my $f    = Chalk::IR::NodeFactory->new;
    my $str = $repr eq 'Str' ? $val : do {
        my $c = $f->make( 'Coerce',
            inputs => [$val], from_repr => $repr, to_repr => 'Str' );
        $c->set_stamp( Chalk::MOP::Type->named('Str') );
        $c;
    };
    my $lb = $f->make( 'Constant', value => '[', const_type => 'string' );
    $lb->set_stamp( Chalk::MOP::Type->named('Str') );
    my $rb = $f->make( 'Constant', value => ']', const_type => 'string' );
    $rb->set_stamp( Chalk::MOP::Type->named('Str') );
    my $print = $f->make( 'Print', inputs => [ $lb, $str, $rb ] );
    $print->set_control_in( $ret->control_in );
    my $u = $f->make( 'Constant', value => undef, const_type => 'undef' );
    $u->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $nret = $f->make_cfg( 'Return', inputs => [$u] );
    $nret->set_control_in($print);
    return $nret;
}

my $PERL = "$ENV{HOME}/.local/share/pvm/versions/5.44.0/bin/perl";
my $SON  = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI  = Chalk::CodeGen::Harness::LLI->lli;

plan skip_all => "perl5-son not found at $SON" unless -f "$SON/B/SoN.pm";

# Compile a corpus_case body through B::SoN -> loader -> Target::LLVM -> lli and
# return what the program prints for corpus_case's value (see print_program). An array in scalar context (assigned
# to a scalar pad) must yield its element count as an Int.
sub run_i64 ($body) {
    my ($fh, $tmp) = Chalk::Test::Temp->file('.pl');
    print $fh "package main;\nsub corpus_case { $body }\n"; close $fh;
    my $json = qx($PERL -I$SON -MO=SoN,sereal,package=main $tmp 2>/dev/null);
    return (undef, "no wire") unless $json =~ /\S/;
    my $graphs = Chalk::IR::Loader->load($json);
    my $mop = (values %$graphs)[0]->mop;
    my $g = $graphs->{'main::corpus_case'} or return (undef, "no graph");
    my $ret = $g->returns->[0] or return (undef, "no Return");
    my $ll  = eval { Chalk::Target::LLVM->lower(print_program($ret), (defined $mop ? (mop => $mop) : ())) };
    return (undef, "lower: $@") if $@;
    my ($lfh, $lltmp) = Chalk::Test::Temp->file('.ll');
    print $lfh $ll; close $lfh;
    my $out = qx($LLI $lltmp 2>&1);
    my $exit = $? >> 8;
    return (undef, "lli exit $exit: $out") if $exit != 0;
    return ($out, undef);
}

# my $n = @a: assigning an array to a scalar imposes scalar context (padsv_store
# over an aggregate value). The result is the count, exactly like `scalar @a`.
subtest 'array assigned to a scalar yields the count (019f300f)' => sub {
    my ($v, $e) = run_i64('my @a = (1, 2, 3); my $n = @a; $n');
    is($v, '[3]', 'my $n = @a prints 3 (count, not ArrayRef)') or diag($e // '');

    # Non-boundary length so a wrong count is caught.
    my ($v5, $e5) = run_i64('my @a = (10, 20, 30, 40, 50); my $n = @a; $n');
    is($v5, '[5]', 'my $n = @a over 5 elems prints 5') or diag($e5 // '');

    # Empty array -> 0.
    my ($v0, $e0) = run_i64('my @a = (); my $n = @a; $n');
    is($v0, '[0]', 'my $n = @a over () prints 0') or diag($e0 // '');
};

# A hash assigned to a scalar (my $n = %h) imposes scalar context: the producer
# wraps it in Length(HashRef), and the backend lowers it as the key count (a
# load of the %Hash count field) -- perl's modern scalar %h. Assert against the
# perl oracle rather than a hardcoded number.
sub oracle_int ($body) {
    my ($fh, $tmp) = Chalk::Test::Temp->file('.pl');
    print $fh "use 5.42.0;\nmy \$_result = do {\n$body\n};\nprint qq{[\$_result]};\n";
    close $fh;
    my $out = qx($PERL $tmp 2>&1); return $out;
}

subtest 'hash in scalar context yields the key count (019f3004)' => sub {
    my $body2 = 'my %h = (a => 1, b => 2); my $n = %h; $n';
    my ($v, $e) = run_i64($body2);
    is($v, oracle_int($body2), 'my $n = %h -> key count (matches perl)') or diag($e // '');

    my $body3 = 'my %h = (a => 1, b => 2, c => 3); my $n = %h; $n';
    my ($v3, $e3) = run_i64($body3);
    is($v3, oracle_int($body3), 'my $n = %h over 3 keys -> 3 (matches perl)') or diag($e3 // '');

    my $body0 = 'my %h = (); my $n = %h; $n';
    my ($v0, $e0) = run_i64($body0);
    is($v0, oracle_int($body0), 'my $n = %h over empty -> 0 (matches perl)') or diag($e0 // '');
};

done_testing();
