function varargout = fnmainiatcomp(varargin)
% FNMAINIATCOMP MATLAB code for fnmainiatcomp.fig
%      FNMAINIATCOMP, by itself, creates a new FNMAINIATCOMP or raises the existing
%      singleton*.
%
%      H = FNMAINIATCOMP returns the handle to a new FNMAINIATCOMP or the handle to
%      the existing singleton*.
%
%      FNMAINIATCOMP('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in FNMAINIATCOMP.M with the given input arguments.
%
%      FNMAINIATCOMP('Property','Value',...) creates a new FNMAINIATCOMP or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before fnmainiatcomp_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to fnmainiatcomp_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help fnmainiatcomp

% Last Modified by GUIDE v2.5 03-Jul-2017 18:40:51

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @fnmainiatcomp_OpeningFcn, ...
                   'gui_OutputFcn',  @fnmainiatcomp_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before fnmainiatcomp is made visible.
function fnmainiatcomp_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to fnmainiatcomp (see VARARGIN)

% Choose default command line output for fnmainiatcomp
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes fnmainiatcomp wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = fnmainiatcomp_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;



function startframe_Callback(hObject, eventdata, handles)
% hObject    handle to startframe (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of startframe as text
%        str2double(get(hObject,'String')) returns contents of startframe as a double


% --- Executes during object creation, after setting all properties.
function startframe_CreateFcn(hObject, eventdata, handles)
% hObject    handle to startframe (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function endframe_Callback(hObject, eventdata, handles)
% hObject    handle to endframe (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of endframe as text
%        str2double(get(hObject,'String')) returns contents of endframe as a double


% --- Executes during object creation, after setting all properties.
function endframe_CreateFcn(hObject, eventdata, handles)
% hObject    handle to endframe (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function framegap_Callback(hObject, eventdata, handles)
% hObject    handle to framegap (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of framegap as text
%        str2double(get(hObject,'String')) returns contents of framegap as a double


% --- Executes during object creation, after setting all properties.
function framegap_CreateFcn(hObject, eventdata, handles)
% hObject    handle to framegap (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pushbutton1.
function pushbutton1_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
intf=str2double(get(handles.startframe,'string'));
endf=str2double(get(handles.endframe,'string'));
fnmainiatcomp2(intf,endf);






function fnmainiatcomp2(intf,endf)
[file, path] = uigetfile('*.avi');
chosenfile = [path, file];
vid = VideoReader(chosenfile);%input video
nf = vid.NumberOfFrames;%number of frames

fr=vid.FrameRate;
if endf~=0 && endf<nf
    nf=endf;
end

tof=0;
xycp=zeros(1,2*(nf-intf+1));angles=zeros(1,nf-intf+1);
x=zeros(1,nf-intf+1);y=zeros(1,nf-intf+1);
b=3;a=7;
sens=0.58;
for in=1:nf-intf+1
    
    frames = read(vid,in+intf-1);
    grayframe=rgb2gray(frames);
    
    [counts, noc]=imhist(grayframe);
    [w1, h1]= size(grayframe);
    avga=dot(counts,noc)/(w1*h1);
    avga=uint8(avga);
    if avga>=253 || avga<=2
        tof=1;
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
    bwframe=imbinarize(cropped,'adaptive','Sensitivity',sens);
    bwframe2=imbinarize(imcomplement(cropped),'adaptive','Sensitivity',sens);%0.58
    
    cropped=bwframe+bwframe2;
    cropped=imfill(cropped);
%     imwrite(cropped,['img_' int2str(in), '.jpg']);
    for i=1:h
        for j=1:w
            if cropped(j,i)==1 || cropped(j,i)==2
                cropped(j,i)=1;
                xc=xc+i;yc=yc+j;bpc=bpc+1;
            else
                cropped(j,i)=0;
            end
        end
    end
    
    yc=yc/bpc; xc=xc/bpc;
    rect=[xc-(h/2)+rta(1,1) yc-(w/2)+rta(1,2) rta(1,3) rta(1,4)];
    
    BWc=cropped;
    
    CC = bwconncomp(BWc, 4);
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
    img6=(img6+254)/255;
    xc2=0;yc2=0; bpc2=1;
    [w,h]= size(img6);
    for i=1:h
        for j=1:w
            if img6(j,i)==0
                xc2=xc2+i;yc2=yc2+j;bpc2=bpc2+1;
            end
        end
    end
    
    yc2=yc2/bpc2; xc2=xc2/bpc2;
    rect1=[xc2-(h/2)+rta(1,1) yc2-(w/2)+rta(1,2) rta(1,3) rta(1,4)];
    img7=imcrop(frames,rect1);
    imwrite(img6,['img100_' int2str(in), '.jpg']);
    imwrite(img7,['jmg100_' int2str(in), '.jpg']);
    
    xycp(1,2*in-1)=xc2+rta(1,1);xycp(1,2*in)=yc2+rta(1,2);
    x(1,in)=xycp(1,2*in-1);y(1,in)=xycp(1,2*in);  
    
    
    injt=b+1;
    if mod(in-1,a)==0
        tmptmp=img6;
        injp=in;
    end
    if in==injp+b
        tmp=tmptmp;injt=in;
        inangles=angles(1,injp);
    end
    if in>=injt
        
        img=img6;
        par.transform = 'euclidean';
        par.levels = 2;
        par.iterations = 5; %iterations per level
        
        ECCWarp = iat_ecc(img, tmp, par);
%         [M,N] = size(tmp);
%         [wimECC, suportECC] = iat_inverse_warping(img, ECCWarp, par.transform, 1:N, 1:M);
%         iat_warping_area(img, ECCWarp, 1:N, 1:M, in);
        
        angles(1,in)=180*acos(ECCWarp(1,1))/pi;
        angles(1,in)=angles(1,in)+inangles;
        clc;
    end
    
end
vx1=zeros(1,nf-intf+1);vy1=zeros(1,nf-intf+1);
v1=zeros(1,nf-intf+1);

for u=1:nf-intf+1
    if u>2 && u<nf-intf
        vx1(1,u)=(-x(1,u+2)+8*x(1,u+1)-8*x(1,u-1)+x(1,u-2))*fr/12;
        vy1(1,u)=(-y(1,u+2)+8*y(1,u+1)-8*y(1,u-1)+y(1,u-2))*fr/12;
    end
    v1(1,u)=((vx1(1,u)^2)+(vy1(1,u)^2))^0.5;
end
angv=zeros(1,nf-intf+1);
for m=3:nf-intf-1
    angv(1,m)=(-angles2(1,m+2)+8*angles2(1,m+1)-8*angles2(1,m-1)+angles2(1,m-2))*fr/(12*finterval);
end

zee=255*ones(w1,h1);
postnplot=insertShape(zee,'Line',xycp,'LineWidth',3,'Color','red');
figure; imshow(postnplot);
figure; plot(angles);
figure; plot(v1);
figure; quiver(x,w1-y,vx1,-vy1);
figure; plot(angv);

time=ones(1,nf-intf+1);
for q=2:nf-intf+1
    time(1,q)=time(1,q)+time(1,q-1);
end
time2=time/30;
FDG=[time2; v1; angles; angv];

fileID = fopen('data.txt','w');
fprintf(fileID,'%6s %16s %26s %36s\r\n','t','linear speed','angles','angular velocity');
fprintf(fileID,'%6.3f %16.8f %26.8 %36.8f\r\n',FDG);
fclose(fileID);

FDG2=[time2; x; y; angles];
fileID = fopen('postn.txt','w');
fprintf(fileID,'%6s %16s %30s %50s\r\n','t','x','y','angles');
fprintf(fileID,'%6.3f %16.8f %26.8f %36.8f\r\n',FDG2);
fclose(fileID);
