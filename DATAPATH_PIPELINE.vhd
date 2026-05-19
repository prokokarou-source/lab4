library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DATAPATH_PIPELINE is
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

        -- Old multicycle write enables.
        -- Kept only for compatibility with the top-level.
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
end DATAPATH_PIPELINE;

architecture Structural of DATAPATH_PIPELINE is

    component IF_Stage
        Port (
            PC_Immed : in  STD_LOGIC_VECTOR (31 downto 0);
            PC_sel   : in  STD_LOGIC;
            PC_LdEn  : in  STD_LOGIC;
            Reset    : in  STD_LOGIC;
            clk      : in  STD_LOGIC;
            Instr    : out STD_LOGIC_VECTOR (31 downto 0)
        );
    end component;

    component DECSTAGE_PIPE
        Port (
            Instr        : in  STD_LOGIC_VECTOR (31 downto 0);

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
    end component;

    component EXEC_Stage
        Port (
            RF_A        : in  STD_LOGIC_VECTOR (31 downto 0);
            RF_B        : in  STD_LOGIC_VECTOR (31 downto 0);
            Immed       : in  STD_LOGIC_VECTOR (31 downto 0);
            ALU_Bin_sel : in  STD_LOGIC;
            ALU_func    : in  STD_LOGIC_VECTOR (3 downto 0);
            ALU_zero    : out STD_LOGIC;
            ALU_out     : out STD_LOGIC_VECTOR (31 downto 0)
        );
    end component;

    component MEM_STAGE
        Port (
            a   : in  STD_LOGIC_VECTOR (9 downto 0);
            d   : in  STD_LOGIC_VECTOR (31 downto 0);
            we  : in  STD_LOGIC;
            clk : in  STD_LOGIC;
            spo : out STD_LOGIC_VECTOR (31 downto 0)
        );
    end component;

    component LS_Stage
        Port (
            input   : in  STD_LOGIC_VECTOR (31 downto 0);
            output  : out STD_LOGIC_VECTOR (31 downto 0);
            control : in  STD_LOGIC
        );
    end component;

    -- IF signals
    signal instr_signal        : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_ld_en_internal   : STD_LOGIC;

    -- IF/ID pipeline register
    signal if_id_instr         : STD_LOGIC_VECTOR(31 downto 0);

    -- DEC outputs
    signal immed_signal        : STD_LOGIC_VECTOR(31 downto 0);
    signal rf_a_signal         : STD_LOGIC_VECTOR(31 downto 0);
    signal rf_b_signal         : STD_LOGIC_VECTOR(31 downto 0);
    signal id_write_reg        : STD_LOGIC_VECTOR(4 downto 0);
    signal id_read_reg_b       : STD_LOGIC_VECTOR(4 downto 0);

    -- ID/EX pipeline register
    signal id_ex_rf_a          : STD_LOGIC_VECTOR(31 downto 0);
    signal id_ex_rf_b          : STD_LOGIC_VECTOR(31 downto 0);
    signal id_ex_immed         : STD_LOGIC_VECTOR(31 downto 0);

    signal id_ex_rs            : STD_LOGIC_VECTOR(4 downto 0);
    signal id_ex_rt            : STD_LOGIC_VECTOR(4 downto 0);
    signal id_ex_wr_reg        : STD_LOGIC_VECTOR(4 downto 0);

    signal id_ex_RF_Wr_En      : STD_LOGIC;
    signal id_ex_RF_WrData_sel : STD_LOGIC;
    signal id_ex_ALU_Bin_sel   : STD_LOGIC;
    signal id_ex_ALU_Func      : STD_LOGIC_VECTOR(3 downto 0);
    signal id_ex_MEM_WrEn      : STD_LOGIC;
    signal id_ex_ByteOp        : STD_LOGIC;

    -- Forwarding signals
    signal alu_in_a_forwarded  : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_in_b_forwarded  : STD_LOGIC_VECTOR(31 downto 0);

    -- EXEC outputs
    signal alu_out_signal      : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_zero_signal     : STD_LOGIC;

    -- EX/MEM pipeline register
    signal ex_mem_alu_out      : STD_LOGIC_VECTOR(31 downto 0);
    signal ex_mem_rf_b         : STD_LOGIC_VECTOR(31 downto 0);
    signal ex_mem_alu_zero     : STD_LOGIC;
    signal ex_mem_wr_reg       : STD_LOGIC_VECTOR(4 downto 0);

    signal ex_mem_RF_Wr_En      : STD_LOGIC;
    signal ex_mem_RF_WrData_sel : STD_LOGIC;
    signal ex_mem_MEM_WrEn      : STD_LOGIC;
    signal ex_mem_ByteOp        : STD_LOGIC;

    -- MEM outputs
    signal mem_out_signal      : STD_LOGIC_VECTOR(31 downto 0);
    signal ls_stage_out        : STD_LOGIC_VECTOR(31 downto 0);

    -- MEM/WB pipeline register
    signal mem_wb_alu_out      : STD_LOGIC_VECTOR(31 downto 0);
    signal mem_wb_mem_out      : STD_LOGIC_VECTOR(31 downto 0);
    signal mem_wb_wr_reg       : STD_LOGIC_VECTOR(4 downto 0);

    signal mem_wb_RF_Wr_En      : STD_LOGIC;
    signal mem_wb_RF_WrData_sel : STD_LOGIC;

    -- WB signal
    signal wb_data             : STD_LOGIC_VECTOR(31 downto 0);

    -- Stall signal
    signal load_use_stall      : STD_LOGIC;

begin

    -- ======================================================
    -- WRITE BACK MUX
    -- RF_WrData_sel = '0' -> ALU result
    -- RF_WrData_sel = '1' -> Memory result
    -- ======================================================

    wb_data <= mem_wb_mem_out when mem_wb_RF_WrData_sel = '1' else
               mem_wb_alu_out;

    -- ======================================================
    -- REGISTER SELECTION
    -- In your original DECSTAGE, write address was always Instr(20 downto 16).
    -- For reading RF_B:
    -- RF_B_sel = '0' -> Instr(15 downto 11), used by R-type
    -- RF_B_sel = '1' -> Instr(20 downto 16), used by immediate/load/store
    -- ======================================================

    id_write_reg <= if_id_instr(20 downto 16);

    id_read_reg_b <= if_id_instr(15 downto 11) when RF_B_sel = '0' else
                     if_id_instr(20 downto 16);

    -- ======================================================
    -- LOAD-USE HAZARD DETECTION
    -- If the instruction in ID/EX is a load and the instruction in IF/ID
    -- needs its destination register, insert one bubble.
    -- ======================================================

    load_use_stall <= '1' when
        id_ex_RF_WrData_sel = '1' and
        id_ex_RF_Wr_En = '1' and
        id_ex_wr_reg /= "00000" and
        (
            id_ex_wr_reg = if_id_instr(25 downto 21) or
            id_ex_wr_reg = id_read_reg_b
        )
    else '0';

    pc_ld_en_internal <= PC_Ld_En and (not load_use_stall);

    -- ======================================================
    -- IF STAGE
    -- ======================================================

    ifstage: IF_Stage port map(
        PC_Immed => id_ex_immed,
        PC_sel   => PC_sel,
        PC_LdEn  => pc_ld_en_internal,
        Reset    => Reset,
        clk      => Clk,
        Instr    => instr_signal
    );

    -- ======================================================
    -- DEC STAGE
    -- Reads instruction from IF/ID.
    -- Writes back from MEM/WB.
    -- ======================================================

    dec: DECSTAGE_PIPE port map(
        Instr        => if_id_instr,

        RF_WrEn      => mem_wb_RF_Wr_En,
        RF_WrAddr    => mem_wb_wr_reg,
        RF_WrData    => wb_data,

        Rf_B_sel     => RF_B_sel,
        CloudControl => CloudControl,

        Clk          => Clk,
        Rst          => Reset,

        Immed        => immed_signal,
        RF_A         => rf_a_signal,
        RF_B         => rf_b_signal
    );

    -- ======================================================
    -- FORWARDING MUXES
    -- Forwarding from EX/MEM or MEM/WB to EX stage.
    -- For load instructions, forwarding from EX/MEM is not used,
    -- because EX/MEM still has the memory address, not the loaded data.
    -- ======================================================

    alu_in_a_forwarded <= ex_mem_alu_out when
        ex_mem_RF_Wr_En = '1' and
        ex_mem_RF_WrData_sel = '0' and
        ex_mem_wr_reg /= "00000" and
        ex_mem_wr_reg = id_ex_rs
    else wb_data when
        mem_wb_RF_Wr_En = '1' and
        mem_wb_wr_reg /= "00000" and
        mem_wb_wr_reg = id_ex_rs
    else id_ex_rf_a;

    alu_in_b_forwarded <= ex_mem_alu_out when
        ex_mem_RF_Wr_En = '1' and
        ex_mem_RF_WrData_sel = '0' and
        ex_mem_wr_reg /= "00000" and
        ex_mem_wr_reg = id_ex_rt
    else wb_data when
        mem_wb_RF_Wr_En = '1' and
        mem_wb_wr_reg /= "00000" and
        mem_wb_wr_reg = id_ex_rt
    else id_ex_rf_b;

    -- ======================================================
    -- EXEC STAGE
    -- ======================================================

    exec: EXEC_Stage port map(
        RF_A        => alu_in_a_forwarded,
        RF_B        => alu_in_b_forwarded,
        Immed       => id_ex_immed,
        ALU_Bin_sel => id_ex_ALU_Bin_sel,
        ALU_func    => id_ex_ALU_Func,
        ALU_zero    => alu_zero_signal,
        ALU_out     => alu_out_signal
    );

    -- ======================================================
    -- MEM STAGE
    -- ======================================================

    mem: MEM_STAGE port map(
        a   => ex_mem_alu_out(11 downto 2),
        d   => ex_mem_rf_b,
        we  => ex_mem_MEM_WrEn,
        clk => Clk,
        spo => mem_out_signal
    );

    lsstage: LS_Stage port map(
        input   => mem_out_signal,
        output  => ls_stage_out,
        control => ex_mem_ByteOp
    );

    -- ======================================================
    -- PIPELINE REGISTERS
    -- ======================================================

    process(Clk, Reset)
    begin
        if Reset = '1' then

            -- IF/ID
            if_id_instr <= (others => '0');

            -- ID/EX
            id_ex_rf_a          <= (others => '0');
            id_ex_rf_b          <= (others => '0');
            id_ex_immed         <= (others => '0');
            id_ex_rs            <= (others => '0');
            id_ex_rt            <= (others => '0');
            id_ex_wr_reg        <= (others => '0');

            id_ex_RF_Wr_En      <= '0';
            id_ex_RF_WrData_sel <= '0';
            id_ex_ALU_Bin_sel   <= '0';
            id_ex_ALU_Func      <= (others => '0');
            id_ex_MEM_WrEn      <= '0';
            id_ex_ByteOp        <= '0';

            -- EX/MEM
            ex_mem_alu_out       <= (others => '0');
            ex_mem_rf_b          <= (others => '0');
            ex_mem_alu_zero      <= '0';
            ex_mem_wr_reg        <= (others => '0');

            ex_mem_RF_Wr_En      <= '0';
            ex_mem_RF_WrData_sel <= '0';
            ex_mem_MEM_WrEn      <= '0';
            ex_mem_ByteOp        <= '0';

            -- MEM/WB
            mem_wb_alu_out       <= (others => '0');
            mem_wb_mem_out       <= (others => '0');
            mem_wb_wr_reg        <= (others => '0');

            mem_wb_RF_Wr_En      <= '0';
            mem_wb_RF_WrData_sel <= '0';

        elsif rising_edge(Clk) then

            -- ==============================================
            -- IF/ID REGISTER
            -- If there is a load-use stall, keep the same instruction.
            -- ==============================================

            if load_use_stall = '0' then
                if_id_instr <= instr_signal;
            end if;

            -- ==============================================
            -- ID/EX REGISTER
            -- If there is a load-use stall, insert bubble.
            -- ==============================================

            if load_use_stall = '1' then

                id_ex_rf_a          <= (others => '0');
                id_ex_rf_b          <= (others => '0');
                id_ex_immed         <= (others => '0');
                id_ex_rs            <= (others => '0');
                id_ex_rt            <= (others => '0');
                id_ex_wr_reg        <= (others => '0');

                id_ex_RF_Wr_En      <= '0';
                id_ex_RF_WrData_sel <= '0';
                id_ex_ALU_Bin_sel   <= '0';
                id_ex_ALU_Func      <= (others => '0');
                id_ex_MEM_WrEn      <= '0';
                id_ex_ByteOp        <= '0';

            else

                id_ex_rf_a          <= rf_a_signal;
                id_ex_rf_b          <= rf_b_signal;
                id_ex_immed         <= immed_signal;

                id_ex_rs            <= if_id_instr(25 downto 21);
                id_ex_rt            <= id_read_reg_b;
                id_ex_wr_reg        <= id_write_reg;

                id_ex_RF_Wr_En      <= RF_Wr_En;
                id_ex_RF_WrData_sel <= RF_WrData_sel;
                id_ex_ALU_Bin_sel   <= ALU_Bin_sel;
                id_ex_ALU_Func      <= ALU_Func;
                id_ex_MEM_WrEn      <= MEM_WrEn;
                id_ex_ByteOp        <= ByteOp;

            end if;

            -- ==============================================
            -- EX/MEM REGISTER
            -- ==============================================

            ex_mem_alu_out       <= alu_out_signal;
            ex_mem_rf_b          <= alu_in_b_forwarded;
            ex_mem_alu_zero      <= alu_zero_signal;
            ex_mem_wr_reg        <= id_ex_wr_reg;

            ex_mem_RF_Wr_En      <= id_ex_RF_Wr_En;
            ex_mem_RF_WrData_sel <= id_ex_RF_WrData_sel;
            ex_mem_MEM_WrEn      <= id_ex_MEM_WrEn;
            ex_mem_ByteOp        <= id_ex_ByteOp;

            -- ==============================================
            -- MEM/WB REGISTER
            -- ==============================================

            mem_wb_alu_out       <= ex_mem_alu_out;
            mem_wb_mem_out       <= ls_stage_out;
            mem_wb_wr_reg        <= ex_mem_wr_reg;

            mem_wb_RF_Wr_En      <= ex_mem_RF_Wr_En;
            mem_wb_RF_WrData_sel <= ex_mem_RF_WrData_sel;

        end if;
    end process;

    -- ======================================================
    -- OUTPUTS TO CONTROL
    -- Control sees the instruction currently in ID stage.
    -- ======================================================

    Instr    <= if_id_instr;
    ALU_zero <= ex_mem_alu_zero;

end Structural;