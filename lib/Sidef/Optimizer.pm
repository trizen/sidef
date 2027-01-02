package Sidef::Optimizer;

use utf8;
use 5.016;
use Scalar::Util qw(refaddr reftype);

use constant {
              STRING        => 'Sidef::Types::String::String',
              NUMBER        => 'Sidef::Types::Number::Number',
              MOD           => 'Sidef::Types::Number::Mod',
              GAUSS         => 'Sidef::Types::Number::Gauss',
              FRACTION      => 'Sidef::Types::Number::Fraction',
              QUADRATIC     => 'Sidef::Types::Number::Quadratic',
              QUATERNION    => 'Sidef::Types::Number::Quaternion',
              REGEX         => 'Sidef::Types::Regex::Regex',
              BOOL          => 'Sidef::Types::Bool::Bool',
              ARRAY         => 'Sidef::Types::Array::Array',
              RANGENUM      => 'Sidef::Types::Range::RangeNumber',
              RANGESTR      => 'Sidef::Types::Range::RangeString',
              DIR_DT        => 'Sidef::DataTypes::Glob::Dir',
              FILE_DT       => 'Sidef::DataTypes::Glob::File',
              PIPE_DT       => 'Sidef::DataTypes::Glob::Pipe',
              NUMBER_DT     => 'Sidef::DataTypes::Number::Number',
              STRING_DT     => 'Sidef::DataTypes::String::String',
              COMPLEX_DT    => 'Sidef::DataTypes::Number::Complex',
              REGEX_DT      => 'Sidef::DataTypes::Regex::Regex',
              GAUSS_DT      => 'Sidef::DataTypes::Number::Gauss',
              MOD_DT        => 'Sidef::DataTypes::Number::Mod',
              FRACTION_DT   => 'Sidef::DataTypes::Number::Fraction',
              QUADRATIC_DT  => 'Sidef::DataTypes::Number::Quadratic',
              QUATERNION_DT => 'Sidef::DataTypes::Number::Quaternion',
              RANGENUM_DT   => 'Sidef::DataTypes::Range::RangeNumber',
              RANGESTR_DT   => 'Sidef::DataTypes::Range::RangeString',
              BACKTICK_DT   => 'Sidef::DataTypes::Glob::Backtick',
              PERL_DT       => 'Sidef::DataTypes::Perl::Perl',
             };

my %dt_table = map { ("Sidef::DataTypes::$_" => "Sidef::Types::$_") } qw(
  Bool::Bool
  Array::Array
  Array::Pair
  Array::Matrix
  Hash::Hash
  Set::Set
  Set::Bag
  Regex::Regex
  String::String
  Number::Number
  Number::Complex
  Number::Fraction
  Number::Gauss
  Number::Mod
  Number::Quadratic
  Number::Quaternion
  Range::RangeNumber
  Range::RangeString
  Glob::Backtick
  Glob::Socket
  Glob::Pipe
  Glob::Dir
  Glob::File
  Perl::Perl
);

my (%loaded_modules, %method_cache, %rule_by_code, %rule_by_name);

sub _type_set {
    return {map { $_ => 1 } @_};
}

sub _resolve_methods {
    my ($package, $label, @names) = @_;

    my $module = ($loaded_modules{$package} //= (($package =~ s{::}{/}gr) . '.pm'));
    exists($INC{$module}) || require($module);

    my $pkg_cache = ($method_cache{$package} //= {});
    return map {
        my $code = ($pkg_cache->{$_} //= UNIVERSAL::can($package, $_)) // die "[ERROR] Invalid method $label: $_";
        [$_, $code];
    } @names;
}

sub _add_signature {
    my ($by_arity, $arity, $sig) = @_;

    my $existing = ($by_arity->[$arity] //= []);

    # Merge 1-arg type sets so a single hash lookup covers all accepted types
    if ($arity == 1 && @$existing) {
        my $current = $existing->[0][0];
        return if $current == $sig->[0];

        my $merged = {%$current};
        @{$merged}{keys %{$sig->[0]}} = values %{$sig->[0]};
        $existing->[0] = [$merged];
        return;
    }

    foreach my $prev (@$existing) {
        my $same = 1;
        foreach my $i (0 .. $arity - 1) {
            if ($prev->[$i] != $sig->[$i]) {
                $same = 0;
                last;
            }
        }
        return if $same;
    }

    push @$existing, $sig;
}

sub _register {
    my ($type, @groups) = @_;

    my $package = $dt_table{$type} // $type;
    my $by_code = ($rule_by_code{$type} //= {});
    my $by_name = ($rule_by_name{$type} //= {});

    foreach my $group (@groups) {
        my ($sig, @names) = @$group;
        my $arity = scalar(@$sig);

        foreach my $entry (_resolve_methods($package, $type, @names)) {
            my ($name, $code) = @$entry;
            my $by_arity = ($by_code->{$code} //= []);
            $by_name->{$name} //= [$code, $by_arity];

            if ($arity == 0) {
                $by_arity->[0] = 1;
            }
            else {
                _add_signature($by_arity, $arity, $sig);
            }
        }
    }
}

sub _lookup_rule {
    my ($ref_obj, $method) = @_;

    my $by_name = $rule_by_name{$ref_obj} // return;
    return $by_name->{$method} if exists $by_name->{$method};

    my $pkg      = $dt_table{$ref_obj} // $ref_obj;
    my $code     = UNIVERSAL::can($pkg, $method);
    my $by_arity = $code ? $rule_by_code{$ref_obj}{$code} : undef;
    return ($by_name->{$method} = ($by_arity ? [$code, $by_arity] : undef));
}

sub _match_rule {
    my ($by_arity, $args) = @_;

    my $arity = scalar(@$args);
    my $entry = $by_arity->[$arity] // return 0;
    return 1 if !ref($entry);    # 0-arg rule

    foreach my $sig (@$entry) {
        my $ok = 1;
        foreach my $i (0 .. $arity - 1) {
            if (!exists $sig->[$i]{ref($args->[$i])}) {
                $ok = 0;
                last;
            }
        }
        return 1 if $ok;
    }

    return 0;
}

{
    my $T_ANY_STR    = _type_set('');
    my $T_STR        = _type_set(STRING);
    my $T_NUM        = _type_set(NUMBER);
    my $T_BOOL       = _type_set(BOOL);
    my $T_ARRAY      = _type_set(ARRAY);
    my $T_MOD        = _type_set(MOD);
    my $T_STR_NUM    = _type_set(STRING,     NUMBER);
    my $T_STR_NUM_RX = _type_set(STRING,     NUMBER, REGEX);
    my $T_MOD_NUM    = _type_set(MOD,        NUMBER);
    my $T_FRAC_NUM   = _type_set(FRACTION,   NUMBER);
    my $T_GAUSS_NUM  = _type_set(GAUSS,      NUMBER);
    my $T_QUAD_NUM   = _type_set(QUADRATIC,  NUMBER);
    my $T_QUAT_NUM   = _type_set(QUATERNION, NUMBER);
    my $T_OTHER_NUM  = _type_set(MOD,        GAUSS, QUADRATIC, QUATERNION, FRACTION);
    my $T_ALL_NUM    = _type_set(NUMBER,     MOD,   GAUSS,     QUADRATIC,  QUATERNION, FRACTION);

    _register(
        STRING,
        [   [$T_STR], qw(
              to downto
              pack concat prepend
              gt lt le ge cmp
              xor and or eq ne
              index crypt
              levenshtein jaro contains overlaps
              begins_with ends_with count range
              sprintf sprintlnf
              encode decode
              )
        ],
        [   [], qw(
              lc uc fc tc wc tclc lcfirst
              pop chop chomp
              chars_len bytes_len graphs_len
              pipe chars bytes lines words backtick graphemes
              ord oct hex bin num not
              first last
              repeat reverse clear sort split range
              is_empty is_palindrome
              trim trim_beg trim_end
              encode_utf8 decode_utf8
              sprintf sprintlnf
              dump to_s apply_escapes unescape quotemeta looks_like_number
              )
        ],
        [   [$T_NUM], qw(
              eq ne mul div repeat char slice
              sprintf sprintlnf shift_left shift_right
              )
        ],
        [[$T_STR_NUM_RX],          qw(split)],
        [[$T_STR, $T_STR],         qw(tr)],
        [[$T_STR, $T_STR, $T_STR], qw(tr)],
        [[$T_NUM, $T_NUM],         qw(slice)],
        [[$T_STR, $T_NUM],         qw(index contains sprintf sprintlnf)],
        [[$T_STR, $T_BOOL],        qw(range)],
    );

    _register(
        MOD,
        [   [], qw(
              abs dump fib lucas inv
              is_inf is_mone is_nan is_neg is_ninf is_one is_pos is_real is_zero
              lift neg norm pretty re sqr sqrt to_s znorder
              not chinese factorial inc dec eval
              )
        ],

        # Mod.method(Mod | Number)
        [   [$T_MOD_NUM], qw(
              + - / * %
              lt gt le ge cmp eq ne and or xor
              << >> **
              eval ChebyshevT ChebyshevU cyclotomic
              )
        ],
        [[$T_MOD], qw(chinese)],

        # Mod.method(Number, Number)
        [[$T_NUM, $T_NUM], qw(LucasU LucasV)],
    );

    _register(
        FRACTION,
        [   [], qw(
              nu de abs ceil floor trunc dump float inv inc dec
              is_mone is_nan is_one is_real is_zero
              lift neg parts pretty round eval sgn sqr to_s to_n not
              )
        ],
        [   [$T_FRAC_NUM], qw(
              + - / * % ** << >>
              lt gt le ge cmp eq ne and or xor
              eval invmod round
              )
        ],
        [[$T_NUM, $T_NUM], qw(powmod)],
    );

    _register(
        GAUSS,
        [   [], qw(
              a b abs ceil conj dump float floor i iabs inv inc dec
              is_imag is_mone is_one is_prime is_real is_zero
              lift neg norm parts pretty round sgn sqr to_c to_s not eval
              )
        ],
        [   [$T_GAUSS_NUM], qw(
              + - / * % ** << >>
              lt gt le ge cmp eq ne and or xor
              gcd gcd_norm eval invmod is_coprime round
              )
        ],
        [[$T_NUM, $T_GAUSS_NUM], qw(powmod)],
    );

    _register(
        QUADRATIC,
        [   [], qw(
              a b abs ceil conj dump float floor inv inc dec not
              is_mone is_one is_zero eval
              lift neg norm parts trace pretty round sgn sqr to_c to_s
              )
        ],
        [   [$T_QUAD_NUM], qw(
              + - / * % ** << >>
              lt gt le ge cmp eq ne and or xor
              eval invmod is_coprime round divmod
              )
        ],
        [[$T_NUM, $T_NUM], qw(powmod)],
    );

    _register(
        QUATERNION,
        [   [], qw(
              a b c d abs ceil conj dump float floor inv inc dec not
              is_mone is_one is_zero
              lift neg norm parts pretty round sgn sqr to_c to_s to_gauss eval
              )
        ],
        [   [$T_QUAT_NUM], qw(
              + - / * % ** << >>
              lt gt le ge cmp eq ne and or xor
              eval invmod is_coprime round
              )
        ],
        [[$T_NUM, $T_NUM], qw(powmod)],
    );

    _register(
        NUMBER,

        # Number.method(Mod | Gauss | Quadratic | Quaternion | Fraction)
        [[$T_OTHER_NUM], qw(+ - * /)],
        [   [$T_NUM], qw(
              + - / * % %% **
              lt gt le ge cmp eq ne and or xor
              sigma usigma prime_sigma prime_usigma is_power
              complex root iroot log next_pow prev_pow max min roundf
              binomial subfactorial invmod
              isub iadd imul idiv ipow imod
              range to xto downto xdownto
              shift_right shift_left
              )
        ],
        [   [], qw(
              inc dec not range
              factorial subfactorial superfactorial hyperfactorial
              lnsuperfactorial lnhyperfactorial
              sqrt isqrt icbrt
              abs int rat float complex norm conj sqr cube
              zeta eta beta gamma Ai Li Li2 Ei
              sigma sigma0 usigma usigma0 prime_sigma prime_usigma
              divisors udivisors factor factor_exp
              exp exp2 exp10 ln log log2 log10
              sin asin sinh asinh
              cos acos cosh acosh
              tan atan tanh atanh
              cot acot coth acoth
              sec sech asec asech
              csc csch acsc acsch
              inf neg sign nan chr
              i pi tau e ln2 phi EulerGamma CatalanG
              is_zero is_one is_nan is_pos is_neg is_even is_odd
              is_inf is_ninf is_int is_prime is_square is_power
              sgn ceil floor length
              ilog ilog2 ilog10
              numerator denominator digits
              as_bin as_oct as_hex as_rat as_frac
              dump eval commify
              )
        ],
        [[$T_NUM, $T_NUM], qw(powmod range)],
    );

    _register(BOOL, [[], qw(not is_true true false to_bool dump)],);

    _register(
        ARRAY,
        [   [], qw(
              first last freq len end is_empty min max sum prod
              zip cartesian permutations derangements circular_permutations
              sort reverse unique last_unique flatten to_s dump
              )
        ],
        [   [$T_NUM], qw(
              count index rindex exists defined contains
              subsets partitions variations variations_with_repetition
              combinations combinations_with_repetition nth_permutation
              div mul rotate first last item slice sum prod
              take_right take_left
              )
        ],
        [   [$T_ARRAY], qw(
              and or xor concat eq ne
              contains_type contains_any contains_all
              )
        ],
        [   [$T_STR], qw(
              pack join index rindex count contains contains_type
              reduce reduce_operator
              )
        ],
        [[$T_ANY_STR], qw(reduce_operator)],
    );

    _register(RANGENUM, [[$T_NUM], qw(from to by sum add sub mul div)], [[], qw(first last reverse min max step flip sum length neg)],);

    _register(RANGESTR, [[$T_NUM], qw(by add sub mul div)], [[], qw(first last reverse min max step flip length neg)],);

    _register(NUMBER_DT,
              [[],               qw(pi tau ln2 EulerGamma CatalanG e i phi nan inf ninf)],
              [[$T_STR_NUM],     qw(new call)],
              [[$T_NUM, $T_NUM], qw(new call)],
              [[$T_STR, $T_NUM], qw(new call)],
             );

    _register(STRING_DT, [[$T_STR_NUM], qw(new call)]);

    _register(REGEX_DT, [[$T_STR], qw(new call)], [[$T_STR, $T_STR], qw(new call)],);

    _register($_, [[$T_STR], qw(new call)])
      for (FILE_DT, PIPE_DT, BACKTICK_DT, PERL_DT, DIR_DT);

    _register(GAUSS_DT, [[$T_ALL_NUM], qw(new call)], [[$T_ALL_NUM, $T_ALL_NUM], qw(new call)],);

    _register(MOD_DT, [[$T_ALL_NUM, $T_ALL_NUM], qw(new call)]);

    _register(FRACTION_DT, [[$T_NUM], qw(new call)], [[$T_ALL_NUM, $T_ALL_NUM], qw(new call)],);

    _register(QUADRATIC_DT, [[$T_ALL_NUM, $T_ALL_NUM, $T_NUM], qw(new call)], [[$T_ALL_NUM, $T_ALL_NUM, $T_NUM, $T_NUM], qw(new call)],);

    _register(QUATERNION_DT, [[$T_ALL_NUM, $T_ALL_NUM, $T_ALL_NUM, $T_ALL_NUM], qw(new call)],);

    _register(RANGENUM_DT, [[$T_NUM, $T_NUM], qw(new call)], [[$T_NUM, $T_NUM, $T_NUM], qw(new call)],);

    _register(RANGESTR_DT,
              [[$T_STR, $T_STR],         qw(call)],
              [[$T_NUM, $T_NUM],         qw(new)],
              [[$T_STR, $T_STR, $T_NUM], qw(call)],
              [[$T_NUM, $T_NUM, $T_NUM], qw(new)],
             );

    _register(COMPLEX_DT, [[], qw(i e pi phi new call)], [[$T_STR_NUM], qw(new call)], [[$T_STR_NUM, $T_STR_NUM], qw(new call)],);
}

# Returns true when the given value depends on the floating-point precision, which can be changed
# at run-time (`Num!PREC = ...`): floating-point and complex numbers (Math::MPFR and Math::MPC), and
# also the containers that hold them. Non-integer rationals are exact, but their string representation
# depends on the precision too, therefore they are included when `$rationals` is true.
sub _depends_on_precision {
    my ($value, $rationals, $seen) = @_;

    my $ref = ref($value) or return 0;

    if ($ref eq NUMBER) {
        my $inner = ref($$value);
        return 1 if $inner eq 'Math::MPFR' or $inner eq 'Math::MPC';
        return ($rationals and $inner eq 'Math::GMPq' and !Math::GMPq::Rmpq_integer_p($$value));
    }

    return 0 if $ref eq STRING or $ref eq BOOL or $ref eq REGEX or $ref eq 'Math::GMPz';
    return 1 if $ref eq 'Math::MPFR' or $ref eq 'Math::MPC';
    return (($rationals and !Math::GMPq::Rmpq_integer_p($value)) ? 1 : 0) if $ref eq 'Math::GMPq';

    my $type = reftype($value);
    if ($type eq 'ARRAY' or $type eq 'HASH') {
        my $id = refaddr($value);
        if ($seen) {
            return 0 if $seen->{$id}++;
        }
        else {
            $seen = {$id => 1};
        }

        foreach my $item ($type eq 'ARRAY' ? @$value : values(%$value)) {
            return 1 if _depends_on_precision($item, $rationals, $seen);
        }
    }

    return 0;
}

sub _any_depends_on_precision {
    my ($values, $rationals) = @_;

    foreach my $value (@$values) {
        return 1 if _depends_on_precision($value, $rationals);
    }

    return 0;
}

sub _opt_if_with {
    my ($self, $obj, $key) = @_;

    foreach my $branch (@{$obj->{$key}}) {
        $branch->{block}{code} = {$self->optimize($branch->{block}{code})};
        $branch->{expr} = {$self->optimize($branch->{expr})};
    }
    if (exists $obj->{else}) {
        $obj->{else}{block}{code} = {$self->optimize($obj->{else}{block}{code})};
    }
}

my $opt_value_once = sub {
    my ($self, $obj) = @_;
    return if !exists($obj->{value}) || $self->{_addr}{refaddr($obj)}++;
    $obj->{value} = {$self->optimize($obj->{value})};
};

my $opt_block_code_once = sub {
    my ($self, $obj) = @_;
    return if $self->{_addr}{refaddr($obj)}++;
    $obj->{block}{code} = {$self->optimize($obj->{block}{code})};
};

my $opt_expr_and_block = sub {
    my ($self, $obj) = @_;
    $obj->{expr} = {$self->optimize($obj->{expr})};
    $obj->{block}{code} = {$self->optimize($obj->{block}{code})};
};

my $opt_expr_field = sub {
    my ($self, $obj) = @_;
    $obj->{expr} = {$self->optimize($obj->{expr})};
};

my %NODE_HANDLERS = (
    'Sidef::Variable::Variable' => sub {
        my ($self, $obj) = @_;
        my $type = $obj->{type};
        return if $type ne 'func' && $type ne 'method';
        return if $self->{_addr}{refaddr($obj)}++;
        $obj->{value} = $self->optimize_expr({self => $obj->{value}});
    },
    'Sidef::Variable::Static' => $opt_value_once,
    'Sidef::Variable::Const'  => $opt_value_once,
    'Sidef::Variable::Define' => $opt_value_once,
    'Sidef::Variable::Init'   => sub {
        my ($self, $obj) = @_;
        return if !exists($obj->{args}) || $self->{_addr}{refaddr($obj)}++;
        $obj->{args} = {$self->optimize($obj->{args})};
    },
    'Sidef::Variable::ClassInit'   => $opt_block_code_once,
    'Sidef::Types::Block::Do'      => $opt_block_code_once,
    'Sidef::Types::Block::Loop'    => $opt_block_code_once,
    'Sidef::Types::Block::Given'   => $opt_block_code_once,
    'Sidef::Types::Block::Gather'  => $opt_block_code_once,
    'Sidef::Types::Block::When'    => $opt_block_code_once,
    'Sidef::Types::Block::Case'    => $opt_block_code_once,
    'Sidef::Types::Block::Default' => $opt_block_code_once,
    'Sidef::Types::Block::Try'     => sub {
        my ($self, $obj) = @_;
        return if $self->{_addr}{refaddr($obj)}++;
        $obj->{try}{code}   = {$self->optimize($obj->{try}{code})};
        $obj->{catch}{code} = {$self->optimize($obj->{catch}{code})} if defined($obj->{catch});
    },
    'Sidef::Types::Block::BlockInit' => sub {
        my ($self, $obj) = @_;
        return if $self->{_addr}{refaddr($obj)}++;
        $obj->{code} = {$self->optimize($obj->{code})};
    },
    'Sidef::Types::Array::HCArray' => sub {
        my ($self, $obj) = @_;
        return if $self->{_addr}{refaddr($obj)}++;
        foreach my $item (@$obj) {
            $item = $self->optimize_expr($item) if ref($item) eq 'HASH';
        }
    },
    'Sidef::Types::Block::If'    => sub { _opt_if_with($_[0], $_[1], 'if') },
    'Sidef::Types::Block::With'  => sub { _opt_if_with($_[0], $_[1], 'with') },
    'Sidef::Types::Block::ForIn' => sub {
        my ($self, $obj) = @_;
        foreach my $loop (@{$obj->{loops}}) {
            $loop->{expr} = {$self->optimize($loop->{expr})};
        }
        $obj->{block}{code} = {$self->optimize($obj->{block}{code})};
    },
    'Sidef::Types::Block::While'   => $opt_expr_and_block,
    'Sidef::Types::Block::ForEach' => $opt_expr_and_block,
    'Sidef::Types::Block::CFor'    => sub {
        my ($self, $obj) = @_;
        foreach my $item (@{$obj->{expr}}) {
            $item = {$self->optimize($item)};
        }
        $obj->{block}{code} = {$self->optimize($obj->{block}{code})};
    },
    'Sidef::Variable::NamedParam' => sub {
        my ($self, $obj) = @_;
        $obj->{value} = [map { {main => [$self->optimize_expr({self => $_})]} } @{$obj->{value}}];
    },
    'Sidef::Meta::PrefixMethod' => $opt_expr_field,
    'Sidef::Types::Block::Take' => $opt_expr_field,
    'Sidef::Meta::Assert'       => sub {
        my ($self, $obj) = @_;
        $obj->{arg} = {$self->optimize($obj->{arg})};
    },
    'Sidef::Meta::Module' => sub {
        my ($self, $obj) = @_;
        $obj->{block}{code} = {$self->optimize($obj->{block}{code})};
    },
    'Sidef::Meta::Included' => sub {
        my ($self, $obj) = @_;
        foreach my $info (@{$obj->{included}}) {
            $info->{ast} = {$self->optimize($info->{ast})};
        }
    },
    'Sidef::Types::Bool::Ternary' => sub {
        my ($self, $obj) = @_;
        $obj->{cond}  = {$self->optimize($obj->{cond})};
        $obj->{true}  = {$self->optimize($obj->{true})};
        $obj->{false} = {$self->optimize($obj->{false})};
    },
);

sub _optimize_args {
    my ($self, $items) = @_;

    return [
        map {
            my $ref = ref($_);
                $ref eq 'HASH' ? {$self->optimize($_)}
              : $ref           ? $self->optimize_expr({self => $_})
              :                  $_;
          } @$items
    ];
}

sub new {
    my ($class, %opts) = @_;
    $opts{_addr} = {};
    bless \%opts, $class;
}

sub optimize_expr {
    my ($self, $expr) = @_;

    if (ref($expr) ne 'HASH') {
        return $expr;    # already an object
    }

    my $self_obj = $expr->{self};
    if (my $ref = ref($self_obj)) {
        if ($ref eq 'HASH') {
            $self_obj = $self->optimize($self_obj);
        }
        elsif (my $handler = $NODE_HANDLERS{$ref}) {
            $handler->($self, $self_obj);
        }
    }

    my $has_ind  = exists($expr->{ind});
    my $has_call = exists($expr->{call});

    if (!$has_ind && !$has_call) {
        return (ref($self_obj) eq 'HASH' ? {self => $self_obj} : $self_obj);
    }

    # Array and hash indices
    my $ind_opt;
    if ($has_ind) {
        $ind_opt = [
            map {
                my $kind = exists($_->{array}) ? 'array' : 'hash';
                scalar {$kind => [map { ref($_) eq 'HASH' ? $self->optimize_expr($_) : $_ } @{$_->{$kind}}]};
            } @{$expr->{ind}}
        ];
    }

    if (!$has_call) {
        return {self => $self_obj, ind => $ind_opt};
    }

    # Method calls on self (+ optional arguments / blocks)
    state $unary_methods = {
                            '-' => 'neg',
                            '√' => 'sqrt',
                            '~' => 'not',
                            '^' => 'range',
                            '+' => undef,
                           };

    my @new_calls;
    my $ref_obj   = ref($self_obj) || undef;
    my $last_call = $#{$expr->{call}};

    foreach my $i (0 .. $last_call) {
        my $call   = $expr->{call}[$i];
        my $method = $call->{method};
        my $new_call;

        if (defined $method) {
            if (ref($method) eq 'HASH') {
                $method = $self->optimize_expr($method) // {self => {}};

                # Optimize `obj.("method")` to `obj.method`
                if (ref($method) eq STRING) {
                    $method = $$method;
                }
            }
            $new_call = {method => $method};
        }
        elsif (exists $call->{keyword}) {
            $new_call = {keyword => $call->{keyword}};
        }
        else {
            $new_call = {};
        }

        # Unary operator simplification (e.g. `-5` -> `5.neg`)
        if (    defined($ref_obj)
            and $ref_obj eq 'Sidef::Operator::Unary'
            and defined($method)
            and !ref($method)
            and exists($unary_methods->{$method})
            and exists($call->{arg})
            and !exists($call->{block})
            and @{$call->{arg}} == 1) {

            if ($method eq '+') {
                my $opt_arg = $self->_optimize_args($call->{arg});
                my $first   = $opt_arg->[0];

                if (ref($first) ne 'HASH') {
                    $self_obj = $first;
                    $ref_obj  = ref($first) || undef;
                    next;
                }

                if (keys(%$first) == 1) {
                    my ($vals) = values(%$first);
                    if (ref($vals) eq 'ARRAY' && @$vals == 1 && ref($vals->[0]) ne 'HASH') {
                        $self_obj = $vals->[0];
                        $ref_obj  = ref($vals->[0]) || undef;
                        next;
                    }
                }

                $new_call->{arg} = $opt_arg;
            }
            else {
                my $opt_obj = $self->optimize_expr(
                                                   {
                                                    self => $call->{arg}[0],
                                                    call => [{method => $unary_methods->{$method}}],
                                                   }
                                                  );

                if (ref($opt_obj) ne 'HASH') {
                    $self_obj = $opt_obj;
                    $ref_obj  = ref($opt_obj) || undef;
                    next;
                }

                if (!$ind_opt && $i == $last_call) {
                    return $opt_obj;
                }

                if (exists $opt_obj->{ind}) {
                    $self_obj = $opt_obj;
                    undef $ref_obj;
                }
                else {
                    $self_obj = $opt_obj->{self};
                    push @new_calls, @{$opt_obj->{call}} if exists $opt_obj->{call};
                    undef $ref_obj;
                }
                next;
            }
        }

        $new_call->{arg}   = $self->_optimize_args($call->{arg})   if exists($call->{arg}) && !exists($new_call->{arg});
        $new_call->{block} = $self->_optimize_args($call->{block}) if exists($call->{block});

        # Constant folding
        if (    defined($ref_obj)
            and defined($method)
            and !ref($method)
            and !exists($new_call->{block})
            and defined(my $rule = _lookup_rule($ref_obj, $method))) {

            my @args;
            my $arg_ok = 1;

            if (exists $new_call->{arg}) {
                if (@{$new_call->{arg}} == 1) {
                    my $first = $new_call->{arg}[0];
                    if (ref($first) eq 'HASH') {
                        if (keys(%$first) == 1) {
                            my ($vals) = values(%$first);
                            @args = @$vals if ref($vals) eq 'ARRAY';
                        }
                        else {
                            $arg_ok = 0;
                        }
                    }
                    else {
                        @args = ($first);
                    }
                }
                else {
                    $arg_ok = 0;
                }
            }

            my ($code, $by_arity) = @$rule;
            if ($arg_ok && _match_rule($by_arity, \@args)) {
                my @inputs = ($self_obj, @args);

                if (!_any_depends_on_precision(\@inputs, 0)) {
                    my $invocant = $dt_table{$ref_obj} // $self_obj;
                    my $result   = $invocant->$code(@args);

                    # A string computed from a rational number also depends on the precision
                    my $inexact = _depends_on_precision($result, 0)
                      || (ref($result) eq STRING && _any_depends_on_precision(\@inputs, 1));

                    if (!$inexact) {
                        $self_obj = $result;
                        $ref_obj  = ref($result) || undef;
                        next;
                    }
                }
            }
        }

        push @new_calls, $new_call;
        undef $ref_obj;
    }

    if (!@new_calls) {
        return $ind_opt
          ? {self => $self_obj, ind => $ind_opt}
          : (ref($self_obj) eq 'HASH' ? {self => $self_obj} : $self_obj);
    }

    return {
            self => $self_obj,
            ($ind_opt ? (ind => $ind_opt) : ()),
            call => \@new_calls,
           };
}

sub optimize {
    my ($self, $struct) = @_;

    my %opt_struct;
    my $last_class;

    foreach my $class (keys %{$struct}) {
        $last_class = $class;
        my $items = $struct->{$class};
        if (@$items) {
            $opt_struct{$class} = [map { scalar $self->optimize_expr($_) } @$items];
        }
    }

    wantarray                                                      ? %opt_struct
      : (defined($last_class) && exists($opt_struct{$last_class})) ? (@{$opt_struct{$last_class}} > 1 ? \%opt_struct : $opt_struct{$last_class}[-1])
      :                                                              undef;
}

1;
