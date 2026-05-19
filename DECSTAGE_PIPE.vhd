library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DECSTAGE_PIPE is
    Port (
        Instr        : in  STD_LOGIC_VECTOR (31 downto 0);

        -- Write Back από MEM/WB pipeline stage
        RF_WrEn      : in  STD_LOGIC;
        RF_WrAddr    : in  STD_LOGIC_VECTOR (4 downto 0);
        RF_WrData    : in  STD_LOGIC_VECTOR (31 downto 0);

        Rf_B_sel     : in  STD_LOGIC;
        CloudControl : in  STD_LOGIC_VECTOR(1 downto 0);

        Clk          : in  STD_LOGIC;
        Rst          : in  STD_LOGIC;

        Immed        : out STD_LOGIC_VECTOR (31 downto 0);
        RF_A         : out STD_LOGIC_VECTOR (31 downto 0);
        RF_B         : out STD_LOGIC_VECTOR (31 downto 0)
    );
end DECSTAGE_PIPE;

architecture Behavioral of DECSTAGE_PIPE is

    -- Register File
    component RegisterFile
        Port (
            Ard1  : in  STD_LOGIC_VECTOR (4 downto 0);
            Ard2  : in  STD_LOGIC_VECTOR (4 downto 0);
            Awr   : in  STD_LOGIC_VECTOR (4 downto 0);
            Dout1 : out STD_LOGIC_VECTOR (31 downto 0);
            Dout2 : out STD_LOGIC_VECTOR (31 downto 0);
            Din   : in  STD_LOGIC_VECTOR (31 downto 0);
            WrEn  : in  STD_LOGIC;
            Clk   : in  STD_LOGIC;
            Rst   : in  STD_LOGIC
        );
    end component;

    -- Cloud
    component Cloud
        Port (
            input   : in  STD_LOGIC_VECTOR (15 downto 0);
            output  : out STD_LOGIC_VECTOR (31 downto 0);
            control : in  STD_LOGIC_VECTOR (1 downto 0)
        );
    end component;

    -- MUX 5 bit
    component Mux5Bit
        Port (
            in0    : in  STD_LOGIC_VECTOR (4 downto 0);
            in1    : in  STD_LOGIC_VECTOR (4 downto 0);
            output : out STD_LOGIC_VECTOR (4 downto 0);
            sel    : in  STD_LOGIC
        );
    end component;

    signal Mux5 : STD_LOGIC_VECTOR (4 downto 0);

begin

    -- Register File
    -- Ard1: πρώτο source register
    -- Ard2: δεύτερο source register, επιλέγεται με Rf_B_sel
    -- Awr : ΔΕΝ έρχεται πια από την Instr του decode.
    --       Έρχεται από το MEM/WB stage, γιατί άλλη εντολή κάνει decode
    --       και άλλη εντολή κάνει write-back στο pipeline.
    rg: RegisterFile port map(
        Ard1  => Instr(25 downto 21),
        Ard2  => Mux5,
        Awr   => RF_WrAddr,
        Dout1 => RF_A,
        Dout2 => RF_B,
        Din   => RF_WrData,
        WrEn  => RF_WrEn,
        Clk   => Clk,
        Rst   => Rst
    );

    -- Mux 5 bit για επιλογή δεύτερου read register
    mux_5: Mux5Bit port map(
        in0    => Instr(15 downto 11),
        in1    => Instr(20 downto 16),
        output => Mux5,
        sel    => Rf_B_sel
    );

    -- Immediate generator
    cld: Cloud port map(
        input   => Instr(15 downto 0),
        output  => Immed,
        control => CloudControl
    );

end Behavioral;