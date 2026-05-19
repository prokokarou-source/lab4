library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity CONTROL_PIPELINE is
    Port (
        -- Instruction input
        Instr : in  STD_LOGIC_VECTOR (31 downto 0);

        Clk   : in  STD_LOGIC;
        Reset : in  STD_LOGIC;

        -- IF Stage
        PC_sel   : out STD_LOGIC;
        PC_Ld_En : out STD_LOGIC;

        -- DEC Stage
        RF_WrData_sel : out STD_LOGIC;
        RF_Wr_En      : out STD_LOGIC;
        RF_B_sel      : out STD_LOGIC;
        CloudControl  : out STD_LOGIC_VECTOR (1 downto 0);

        -- EXEC Stage
        ALU_zero    : in  STD_LOGIC;
        ALU_Bin_sel : out STD_LOGIC;
        ALU_Func    : out STD_LOGIC_VECTOR (3 downto 0);

        -- MEM Stage
        ByteOp   : out STD_LOGIC;
        MEM_WrEn : out STD_LOGIC;

        -- Παλιά multi-cycle write enables.
        -- Στο pipeline datapath δεν χρησιμοποιούνται ουσιαστικά.
        Instr_Reg_WE : out STD_LOGIC;
        RF_A_Reg_WE  : out STD_LOGIC;
        RF_B_Reg_WE  : out STD_LOGIC;
        Immed_Reg_WE : out STD_LOGIC;
        ALU_Reg_WE   : out STD_LOGIC;
        Zero_Reg_WE  : out STD_LOGIC;
        MEM_Reg_WE   : out STD_LOGIC
    );
end CONTROL_PIPELINE;

architecture Behavioral of CONTROL_PIPELINE is

    signal OpCode : STD_LOGIC_VECTOR(5 downto 0);
    signal func   : STD_LOGIC_VECTOR(5 downto 0);

begin

    OpCode <= Instr(31 downto 26);
    func   <= Instr(5 downto 0);

    process(OpCode, func, ALU_zero)
    begin

        -- ======================================================
        -- DEFAULT VALUES
        -- ======================================================

        -- Στο pipeline κανονικά το PC προχωρά κάθε κύκλο.
        -- Το stall το χειρίζεται εσωτερικά το DATAPATH_PIPELINE.
        PC_sel   <= '0';
        PC_Ld_En <= '1';

        RF_WrData_sel <= '0';
        RF_Wr_En      <= '0';
        RF_B_sel      <= '1';
        CloudControl  <= "00";

        ALU_Bin_sel   <= '0';
        ALU_Func      <= "0000";

        ByteOp        <= '0';
        MEM_WrEn      <= '0';

        -- Αυτά υπάρχουν μόνο για συμβατότητα με το παλιό top-level.
        -- Στο νέο DATAPATH_PIPELINE δεν χρησιμοποιούνται.
        Instr_Reg_WE  <= '1';
        RF_A_Reg_WE   <= '1';
        RF_B_Reg_WE   <= '1';
        Immed_Reg_WE  <= '1';
        ALU_Reg_WE    <= '1';
        Zero_Reg_WE   <= '1';
        MEM_Reg_WE    <= '1';

        -- ======================================================
        -- CONTROL PER INSTRUCTION
        -- ======================================================

        case OpCode is

            -- ==================================================
            -- R-type instructions
            -- add, sub, and, or, not, shifts, rol, ror
            -- Write destination: rd = Instr(15 downto 11)
            -- ==================================================
            when "100000" =>

                RF_B_sel      <= '0';
                RF_WrData_sel <= '0';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '0';
                MEM_WrEn      <= '0';
                ByteOp        <= '0';

                case func is

                    -- ADD
                    when "110000" =>
                        ALU_Func <= "0000";

                    -- SUB
                    when "110001" =>
                        ALU_Func <= "0001";

                    -- AND
                    when "110010" =>
                        ALU_Func <= "0010";

                    -- OR
                    when "110011" =>
                        ALU_Func <= "0011";

                    -- NOT
                    when "110100" =>
                        ALU_Func <= "0100";

                    -- Arithmetic shift right by 1
                    when "111000" =>
                        ALU_Func <= "1000";

                    -- Logical shift right by 1
                    when "111001" =>
                        ALU_Func <= "1001";

                    -- Logical shift left by 1
                    when "111010" =>
                        ALU_Func <= "1010";

                    -- ROL
                    when "111100" =>
                        ALU_Func <= "1100";

                    -- ROR
                    when "111101" =>
                        ALU_Func <= "1101";

                    when others =>
                        ALU_Func <= "0000";

                end case;

            -- ==================================================
            -- LI
            -- Write destination: rt = Instr(20 downto 16)
            -- ==================================================
            when "111000" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0000";

                MEM_WrEn      <= '0';
                ByteOp        <= '0';

            -- ==================================================
            -- LUI
            -- ==================================================
            when "111001" =>

                RF_B_sel      <= '1';
                CloudControl  <= "10";

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0000";

                MEM_WrEn      <= '0';
                ByteOp        <= '0';

            -- ==================================================
            -- ADDI
            -- ==================================================
            when "110000" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0000";

                MEM_WrEn      <= '0';
                ByteOp        <= '0';

            -- ==================================================
            -- ANDI
            -- ==================================================
            when "110010" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0010";

                MEM_WrEn      <= '0';
                ByteOp        <= '0';

            -- ==================================================
            -- ORI
            -- ==================================================
            when "110011" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0011";

                MEM_WrEn      <= '0';
                ByteOp        <= '0';

            -- ==================================================
            -- LB
            -- Address = RF_A + Immed
            -- Write data comes from memory
            -- ==================================================
            when "000011" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '1';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0000";

                MEM_WrEn      <= '0';
                ByteOp        <= '1';

            -- ==================================================
            -- LW
            -- Address = RF_A + Immed
            -- Write data comes from memory
            -- ==================================================
            when "001111" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '1';
                RF_Wr_En      <= '1';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0000";

                MEM_WrEn      <= '0';
                ByteOp        <= '0';

            -- ==================================================
            -- SW
            -- Address = RF_A + Immed
            -- Memory write enabled
            -- ==================================================
            when "011111" =>

                RF_B_sel      <= '1';
                CloudControl  <= "01";

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '0';

                ALU_Bin_sel   <= '1';
                ALU_Func      <= "0000";

                MEM_WrEn      <= '1';
                ByteOp        <= '0';

            -- ==================================================
            -- B
            -- Basic branch support
            -- ==================================================
            when "111111" =>

                RF_B_sel      <= '1';
                CloudControl  <= "11";

                RF_Wr_En      <= '0';
                ALU_Bin_sel   <= '0';
                ALU_Func      <= "0001";

                PC_sel        <= '1';
                PC_Ld_En      <= '1';

                MEM_WrEn      <= '0';

            -- ==================================================
            -- BEQ
            -- Basic branch support
            -- ==================================================
            when "010000" =>

                RF_B_sel      <= '1';
                CloudControl  <= "11";

                RF_Wr_En      <= '0';
                ALU_Bin_sel   <= '0';
                ALU_Func      <= "0001";

                if ALU_zero = '1' then
                    PC_sel   <= '1';
                    PC_Ld_En <= '1';
                else
                    PC_sel   <= '0';
                    PC_Ld_En <= '1';
                end if;

                MEM_WrEn      <= '0';

            -- ==================================================
            -- BNE
            -- Basic branch support
            -- ==================================================
            when "010001" =>

                RF_B_sel      <= '1';
                CloudControl  <= "11";

                RF_Wr_En      <= '0';
                ALU_Bin_sel   <= '0';
                ALU_Func      <= "0001";

                if ALU_zero = '0' then
                    PC_sel   <= '1';
                    PC_Ld_En <= '1';
                else
                    PC_sel   <= '0';
                    PC_Ld_En <= '1';
                end if;

                MEM_WrEn      <= '0';

            -- ==================================================
            -- Unknown instruction / NOP
            -- ==================================================
            when others =>

                PC_sel        <= '0';
                PC_Ld_En      <= '1';

                RF_WrData_sel <= '0';
                RF_Wr_En      <= '0';
                RF_B_sel      <= '1';
                CloudControl  <= "00";

                ALU_Bin_sel   <= '0';
                ALU_Func      <= "0000";

                ByteOp        <= '0';
                MEM_WrEn      <= '0';

        end case;

    end process;

end Behavioral;