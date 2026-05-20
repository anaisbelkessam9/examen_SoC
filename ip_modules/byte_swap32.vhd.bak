library ieee;
use ieee.std_logic_1164.all;

entity byte_swap32 is
    port (
        data_in  : in  std_logic_vector(31 downto 0);
        mode     : in  std_logic;
        data_out : out std_logic_vector(31 downto 0)
    );
end entity byte_swap32;

architecture rtl of byte_swap32 is
begin

    data_out <= data_in(7 downto 0)   & data_in(15 downto 8)  &
                data_in(23 downto 16) & data_in(31 downto 24)
                when mode = '0' else

                data_in(15 downto 8)  & data_in(7 downto 0)   &
                data_in(31 downto 24) & data_in(23 downto 16);

end architecture rtl;