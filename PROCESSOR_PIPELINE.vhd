library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity PROCESSOR_PIPELINE is
    Port (
        Clk   : in  STD_LOGIC;
        Reset : in  STD_LOGIC
    );
end PROCESSOR_PIPELINE;

architecture Behavioral of PROCESSOR_PIPELINE is

    component CONTROL_PIPELINE
        Port (
            Instr : in  STD_LOGIC_VECTOR (31 downto 0);

            Clk   : in  STD_LOGIC;
            Reset : in  STD_LOGIC;

            PC_sel   : out STD_LOGIC;
            PC_Ld_En : out STD_LOGIC;

            RF_WrData_sel : out STD_LOGIC;
            RF_Wr_En      : out STD_LOGIC;
            RF_B_sel      : out STD_LOGIC;
            CloudControl  : out STD_LOGIC_VECTOR (1 downto 0);

            ALU_zero    : in  STD_LOGIC;
            ALU_Bin_sel : out STD_LOGIC;
            ALU_Func    : out STD_LOGIC_VECTOR (3 downto 0);

            ByteOp   : out STD_LOGIC;
            MEM_WrEn : out STD_LOGIC;

            Instr_Reg_WE : out STD_LOGIC;
            RF_A_Reg_WE  : out STD_LOGIC;
            RF_B_Reg_WE  : out STD_LOGIC;
            Immed_Reg_WE : out STD_LOGIC;
            ALU_Reg_WE   : out STD_LOGIC;
            Zero_Reg_WE  : out STD_LOGIC;
            MEM_Reg_WE   : out STD_LOGIC
        );
    end component;

    component DATAPATH_PIPELINE
        Port (
            PC_sel        : in  STD_LOGIC;
            Reset         : in  STD_LOGIC;
            PC_Ld_En      : in  STD_LOGIC;
            Clk           : in  STD_LOGIC;

            RF_B_sel      : in  STD_LOGIC;
            RF_WrData_sel : in  STD_LOGIC;
            CloudControl  : in  STD_LOGIC_VECTOR (1 downto 0);
            RF_Wr_En      : in  STD_LOGIC;

            ALU_Bin_sel   : in  STD_LOGIC;
            ALU_Func      : in  STD_LOGIC_VECTOR(3 downto 0);

            MEM_WrEn      : in  STD_LOGIC;
            ByteOp        : in  STD_LOGIC;

            Instr_Reg_WE  : in  STD_LOGIC;
            RF_A_Reg_WE   : in  STD_LOGIC;
            RF_B_Reg_WE   : in  STD_LOGIC;
            Immed_Reg_WE  : in  STD_LOGIC;
            ALU_Reg_WE    : in  STD_LOGIC;
            Zero_Reg_WE   : in  STD_LOGIC;
            MEM_Reg_WE    : in  STD_LOGIC;

            ALU_zero      : out STD_LOGIC;
            Instr         : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal PC_sel_sig        : STD_LOGIC;
    signal PC_LdEn_sig       : STD_LOGIC;

    signal RF_WrData_sel_sig : STD_LOGIC;
    signal RF_Wr_En_sig      : STD_LOGIC;
    signal RF_B_sel_sig      : STD_LOGIC;
    signal CloudControl_sig  : STD_LOGIC_VECTOR(1 downto 0);

    signal ALU_Bin_sel_sig   : STD_LOGIC;
    signal ALU_Func_sig      : STD_LOGIC_VECTOR(3 downto 0);
    signal ALU_zero_sig      : STD_LOGIC;

    signal ByteOp_sig        : STD_LOGIC;
    signal MEM_WrEn_sig      : STD_LOGIC;

    signal Instr_sig         : STD_LOGIC_VECTOR(31 downto 0);

    signal Instr_Reg_WE_sig  : STD_LOGIC;
    signal RF_A_Reg_WE_sig   : STD_LOGIC;
    signal RF_B_Reg_WE_sig   : STD_LOGIC;
    signal Immed_Reg_WE_sig  : STD_LOGIC;
    signal ALU_Reg_WE_sig    : STD_LOGIC;
    signal Zero_Reg_WE_sig   : STD_LOGIC;
    signal MEM_Reg_WE_sig    : STD_LOGIC;

begin

    cpath: CONTROL_PIPELINE port map(
        Instr         => Instr_sig,

        Clk           => Clk,
        Reset         => Reset,

        PC_sel        => PC_sel_sig,
        PC_Ld_En      => PC_LdEn_sig,

        RF_WrData_sel => RF_WrData_sel_sig,
        RF_Wr_En      => RF_Wr_En_sig,
        RF_B_sel      => RF_B_sel_sig,
        CloudControl  => CloudControl_sig,

        ALU_zero      => ALU_zero_sig,
        ALU_Bin_sel   => ALU_Bin_sel_sig,
        ALU_Func      => ALU_Func_sig,

        ByteOp        => ByteOp_sig,
        MEM_WrEn      => MEM_WrEn_sig,

        Instr_Reg_WE  => Instr_Reg_WE_sig,
        RF_A_Reg_WE   => RF_A_Reg_WE_sig,
        RF_B_Reg_WE   => RF_B_Reg_WE_sig,
        Immed_Reg_WE  => Immed_Reg_WE_sig,
        ALU_Reg_WE    => ALU_Reg_WE_sig,
        Zero_Reg_WE   => Zero_Reg_WE_sig,
        MEM_Reg_WE    => MEM_Reg_WE_sig
    );

    dpath: DATAPATH_PIPELINE port map(
        PC_sel        => PC_sel_sig,
        Reset         => Reset,
        PC_Ld_En      => PC_LdEn_sig,
        Clk           => Clk,

        RF_B_sel      => RF_B_sel_sig,
        RF_WrData_sel => RF_WrData_sel_sig,
        CloudControl  => CloudControl_sig,
        RF_Wr_En      => RF_Wr_En_sig,

        ALU_Bin_sel   => ALU_Bin_sel_sig,
        ALU_Func      => ALU_Func_sig,

        MEM_WrEn      => MEM_WrEn_sig,
        ByteOp        => ByteOp_sig,

        Instr_Reg_WE  => Instr_Reg_WE_sig,
        RF_A_Reg_WE   => RF_A_Reg_WE_sig,
        RF_B_Reg_WE   => RF_B_Reg_WE_sig,
        Immed_Reg_WE  => Immed_Reg_WE_sig,
        ALU_Reg_WE    => ALU_Reg_WE_sig,
        Zero_Reg_WE   => Zero_Reg_WE_sig,
        MEM_Reg_WE    => MEM_Reg_WE_sig,

        ALU_zero      => ALU_zero_sig,
        Instr         => Instr_sig
    );

end Behavioral;