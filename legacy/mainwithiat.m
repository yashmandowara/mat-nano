clc;
clear;
close all;

[file, path] = uigetfile('*.avi','Select Video to be analysed');
chosenfile = [path, file];
vid = VideoReader(chosenfile);%input video
nf = vid.NumberOfFrames;%number of frames

outputv=VideoWriter('track_jmg.avi');%ouput video
outputv2=VideoWriter('track_jmg2.avi');%output video 2
outputv.FrameRate=vid.FrameRate;
outputv2.FrameRate=vid.FrameRate;
fr=vid.FrameRate;
open(outputv)
open(outputv2)
prompt='Desired Initial Frame: ';
intf=input(prompt);
prompt2='Desired End Frame: ';
endf=input(prompt2);
if endf~=0
    nf=endf;
end

rta=zeros(1, 4);
tof=0;
xycp=zeros(1,2*(nf-intf+1));angles=zeros(1,nf-intf+1);
vx=zeros(1,nf-intf+1);vy=zeros(1,nf-intf+1);
v=zeros(1,nf-intf+1);
x=zeros(1,nf-intf+1);y=zeros(1,nf-intf+1);

for in=1:nf-intf+1
    
    frames = read(vid,in+intf-1);
    grayframe=rgb2gray(frames);
    
    [counts, noc]=imhist(grayframe);
    [w1, h1]= size(grayframe);
    avga=dot(counts,noc)/(w1*h1);
    
    if avga>=254 || avga<=1
        tof=1;
        writeVideo(outputv, frames);
        if in~=1
            angles(1,in)=angles(1,in)+angles(1,in-1);
            x(1,in)=x(1,in-1);y(1,in)=y(1,in-1);
            xycp(1,2*in-1)=xycp(1,2*in-3);
            xycp(1,2*in)=xycp(1,2*in-2);
        end
        continue
    end
    
    if in==1 || tof==1
        img1f=figure(1);
        imshow(frames);
        rect=getrect;
        close (img1f);
        tof=0;
    end
    
    rta= rect;
    cropped=imcrop(grayframe,rect);
    xc=0;yc=0;bpc=1;
    [w, h]= size(cropped);
    lvl=graythresh(cropped);
    bwframe=im2bw(grayframe,lvl);
    cropped=255*im2bw(cropped,lvl);
    [wb,hb]= size(bwframe);
    img8 = 255*ones(wb,hb);
    
    for i=1:h
        for j=1:w
            if cropped(j,i)==0
                xc=xc+i;yc=yc+j;bpc=bpc+1;
            end
        end
    end
    
    yc=yc/bpc; xc=xc/bpc;
    rect=[xc-(h/2)+rta(1,1) yc-(w/2)+rta(1,2) rta(1,3) rta(1,4)];
    
    img6=imcrop(bwframe, rect);
    
    BWc=imcomplement(img6);
    
    CC = bwconncomp(BWc);
    numPixels = cellfun(@numel,CC.PixelIdxList);
    [biggest,idx] = max(numPixels);
    
    for ip= 1:CC.NumObjects
        if (ip~=idx)
            BWc(CC.PixelIdxList{ip})= 0 ;
        else
            BWc(CC.PixelIdxList{ip})= 255 ;
        end
    end
    
    img6=imcomplement(BWc);
    [row,col] = find (BWc);
    [s1,s2] = size(row);
    
    xc1=(sum(row))/s1;
    yc1=(sum(col))/s1;
    
    xc2=0;yc2=0; bpc2=1;
    [w,h]= size(img6);
    for i=1:h
        for j=1:w
            if img6(j,i)==0
                xc2=xc2+i;yc2=yc2+j;bpc2=bpc2+1;
            end
        end
    end
    
    rectu = uint16(rect);
    
    for i=1:rectu(1,3)
        for j=1:rectu(1,4)
            img8(j+rectu(1,2),i+rectu(1,1))= img6(j,i);
        end
    end
    
    yc2=yc2/bpc2; xc2=xc2/bpc2;
    rect1=[xc2-(h/2)+rta(1,1) yc2-(w/2)+rta(1,2) rta(1,3) rta(1,4)];
    
    rect3=[xc1-(h/2)+rta(1,1) yc1-(w/2)+rta(1,2) rta(1,3) rta(1,4)];
    
    mframes1=insertShape(frames,'rectangle',rect1,'Linewidth',3,'Color','blue');
    mframes=insertShape(frames,'rectangle',rect3,'Linewidth',3,'Color','red');
    imwrite(img6,['jmg100_' int2str(in), '.jpg']);
    writeVideo(outputv, mframes);
    writeVideo(outputv2, mframes1);
    
    xycp(1,2*in-1)=xc2+rta(1,1);xycp(1,2*in)=yc2+rta(1,2);
    x(1,in)=xycp(1,2*in-1);y(1,in)=xycp(1,2*in);
    if mod(in-1,3)==0
        tmp=img6;
        inj=in-1;
    end
    img = img6;
    
    par.transform = 'euclidean';
    par.levels = 2;
    par.iterations = 5; %iterations per level
    
    %LKWarp = iat_LucasKanade(img, tmp, par);
    ECCWarp = iat_ecc(img, tmp, par);
    
    [M,N] = size(tmp);
    [wimECC, suportECC] = iat_inverse_warping(img, ECCWarp, par.transform, 1:N, 1:M);
    
    [~, grayerrorECC] = iat_error2gray(tmp,wimECC,suportECC);
    angles(1,in)=180*acos(ECCWarp(1,1))/pi;
    if inj~=0
        angles(1,in)=angles(1,in)+angles(1,inj);
        vx(1,in)=(xycp(1,2*in-1)-xycp(1,2*in-3))*fr;
        vy(1,in)=(xycp(1,2*in)-xycp(1,2*in-2))*fr;
        v(1,in)=((vx(1,in)^2)+(vy(1,in)^2))^0.5;
    end
    clc;
    
end
vx1=zeros(1,nf-intf+1);vy1=zeros(1,nf-intf+1);
v1=zeros(1,nf-intf+1);

for u=1:nf-intf+1
    if u>2 && u<nf-intf
        vx1(1,u)=(-x(1,u+2)+8*x(1,u+1)-8*x(1,u-1)+x(1,u-2))*fr/12;
        vy1(1,u)=(-y(1,u+2)+8*y(1,u+1)-8*y(1,u-1)+y(1,u-2))*fr/12;
    else
        vx1(1,u)=vx(1,u);vy1(1,u)=vy(1,u);
    end
    v1(1,u)=((vx1(1,u)^2)+(vy1(1,u)^2))^0.5;
end
close(outputv)
close(outputv2)

zee=255*ones(w1,h1);
postnplot=insertShape(zee,'Line',xycp,'LineWidth',3,'Color','red');
figure; imshow(postnplot);
figure; plot(angles);
figure; plot(v1);
figure; quiver(x,w1-y,vx,-vy);
figure; quiver(x,w1-y,vx1,-vy1);
figure; plot(transpose(angles),transpose(v1));