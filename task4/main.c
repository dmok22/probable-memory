
volatile unsigned *vga = (volatile unsigned *) 0x00004000; /* VGA adapter base address */
//#include "C:\intelFPGA_lite\CPEN_311\Lab_4\task4\vga_plot.c"

unsigned char pixel_list[] = {
	#include "../misc/pixels.txt"
};
unsigned num_pixels = sizeof(pixel_list)/2;
void vga_plot(unsigned x, unsigned y, unsigned colour)
{
    /* your code here */
    unsigned int result = (0x00) | (y << 24) | (x << 16) | (0x00 << 8) | colour;
    *vga = result;
}
int weight (unsigned a, unsigned b);

int main()
{
	//*hex = 0x00;
	unsigned int a;
	unsigned int b;
	unsigned int i;
	unsigned int result = 0;
	for (a=0; a<160;a++){
		for (b=0;b<120;b++){
			vga_plot(a,b,0);
		}
	}
	
	for (i = 0; i < num_pixels; i++){
		result= weight(pixel_list[2*i], pixel_list[2*i + 1]);
		vga_plot(pixel_list[2*i], pixel_list[2*i + 1], result);
	}
			

	return 0;
}


int weight(unsigned a, unsigned b)
{
	unsigned int i;
	unsigned int weight =0; 
	for (i = 0; i < num_pixels; i++){
					if (a==pixel_list[2*i] && b==pixel_list[2*i+1]){
						weight +=16;
					}
					if ((a-1)==pixel_list[2*i] && b==pixel_list[2*i+1]){
						weight += 8;
					}
					if ((a+1)==pixel_list[2*i] && b==pixel_list[2*i+1]){
						weight += 8;
					}
					if (a==pixel_list[2*i] && (b-1)==pixel_list[2*i+1]){
						weight += 8;
					}
					if (a==pixel_list[2*i] && (b+1)==pixel_list[2*i+1]){
						weight += 8;
					}
					if (a==pixel_list[2*i] && (b+2)==pixel_list[2*i+1]){
						weight += 4;
					}
					if (a==pixel_list[2*i] && (b-2)==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a+2)==pixel_list[2*i] && b==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a-2)==pixel_list[2*i] && b==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a-1)==pixel_list[2*i] && (b+1)==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a-1)==pixel_list[2*i] && (b-1)==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a+1)==pixel_list[2*i] && (b-1)==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a+1)==pixel_list[2*i] && (b+1)==pixel_list[2*i+1]){
						weight += 4;
					}
					if ((a+2)==pixel_list[2*i] && (b+1)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a+2)==pixel_list[2*i] && (b-1)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a+1)==pixel_list[2*i] && (b+2)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a+1)==pixel_list[2*i] && (b-2)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a-2)==pixel_list[2*i] && (b+1)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a-2)==pixel_list[2*i] && (b-1)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a-1)==pixel_list[2*i] && (b+2)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a-1)==pixel_list[2*i] && (b-2)==pixel_list[2*i+1]){
						weight += 2;
					}
					if ((a+2)==pixel_list[2*i] && (b-2)==pixel_list[2*i+1]){
						weight += 1;
					}
					if ((a+2)==pixel_list[2*i] && (b+2)==pixel_list[2*i+1]){
						weight += 1;
					}
					if ((a-2)==pixel_list[2*i] && (b-2)==pixel_list[2*i+1]){
						weight += 1;
					}
					if ((a-2)==pixel_list[2*i] && (b+2)==pixel_list[2*i+1]){
						weight += 1;
					}
					
	}
	return ((weight*255)/100);
}