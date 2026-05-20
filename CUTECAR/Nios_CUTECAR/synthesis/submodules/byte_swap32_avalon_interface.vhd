library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity byte_swap32_avalon_interface is
    port (
        clock      : in  std_logic;
        resetn     : in  std_logic;

        address    : in  std_logic_vector(1 downto 0);
        chipselect : in  std_logic;
        write      : in  std_logic;
        read       : in  std_logic;
        byteenable : in  std_logic_vector(3 downto 0);
        writedata  : in  std_logic_vector(31 downto 0);
        readdata   : out std_logic_vector(31 downto 0)
    );
end entity byte_swap32_avalon_interface;

architecture rtl of byte_swap32_avalon_interface is

    signal data_reg : std_logic_vector(31 downto 0) := (others => '0');
    signal mode_reg : std_logic := '0';
    signal reverse  : std_logic_vector(31 downto 0);

begin

    --------------------------------------------------------------------
    -- Reverse logic
    --------------------------------------------------------------------
    -- mode = 0:
    -- [Octet3 | Octet2 | Octet1 | Octet0]
    -- becomes
    -- [Octet0 | Octet1 | Octet2 | Octet3]
    --
    -- mode = 1:
    -- [Octet3 | Octet2 | Octet1 | Octet0]
    -- becomes
    -- [Octet1 | Octet0 | Octet3 | Octet2]
    --------------------------------------------------------------------

    reverse <= data_reg(7 downto 0)   & data_reg(15 downto 8)  &
               data_reg(23 downto 16) & data_reg(31 downto 24)
               when mode_reg = '0' else

               data_reg(15 downto 8)  & data_reg(7 downto 0)   &
               data_reg(31 downto 24) & data_reg(23 downto 16);

    --------------------------------------------------------------------
    -- Write process
    --------------------------------------------------------------------
    process(clock, resetn)
    begin
        if resetn = '0' then

            data_reg <= (others => '0');
            mode_reg <= '0';

        elsif rising_edge(clock) then

            if chipselect = '1' and write = '1' then

                case address is

                    ----------------------------------------------------
                    -- 0x00 : DATA_IN
                    ----------------------------------------------------
                    when "00" =>

                        if byteenable(0) = '1' then
                            data_reg(7 downto 0) <= writedata(7 downto 0);
                        end if;

                        if byteenable(1) = '1' then
                            data_reg(15 downto 8) <= writedata(15 downto 8);
                        end if;

                        if byteenable(2) = '1' then
                            data_reg(23 downto 16) <= writedata(23 downto 16);
                        end if;

                        if byteenable(3) = '1' then
                            data_reg(31 downto 24) <= writedata(31 downto 24);
                        end if;

                    ----------------------------------------------------
                    -- 0x04 : MODE
                    ----------------------------------------------------
                    when "01" =>

                        if byteenable(0) = '1' then
                            mode_reg <= writedata(0);
                        end if;

                    when others =>
                        null;

                end case;

            end if;

        end if;
    end process;

    --------------------------------------------------------------------
    -- Read process
    --------------------------------------------------------------------
    process(address, chipselect, read, data_reg, mode_reg, reverse)
    begin

        readdata <= (others => '0');

        if chipselect = '1' and read = '1' then

            case address is

                --------------------------------------------------------
                -- 0x00 : DATA_IN
                --------------------------------------------------------
                when "00" =>
                    readdata <= data_reg;

                --------------------------------------------------------
                -- 0x04 : MODE
                --------------------------------------------------------
                when "01" =>
                    readdata <= x"0000000" & "000" & mode_reg;

                --------------------------------------------------------
                -- 0x08 : REVERSE
                --------------------------------------------------------
                when "10" =>
                    readdata <= reverse;

                when others =>
                    readdata <= (others => '0');

            end case;

        end if;

    end process;

end architecture rtl;