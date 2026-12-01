function [x,y,h,kappa,r]=arc_reference(t,speed,k0)
%ARC_REFERENCE Exact geometry of six tangent-continuous 5 s arcs.
x=zeros(size(t));y=x;h=x;startX=0;startY=0;startH=0;
for arc=1:6
    left=5*(arc-1);curv=k0*(-1)^(arc-1);mask=t>=left&t<=left+5;
    elapsed=t(mask)-left;angle=startH+speed*curv*elapsed;
    x(mask)=startX+(sin(angle)-sin(startH))/curv;
    y(mask)=startY-(cos(angle)-cos(startH))/curv;
    h(mask)=angle;
    endH=startH+speed*curv*5;
    startX=startX+(sin(endH)-sin(startH))/curv;
    startY=startY-(cos(endH)-cos(startH))/curv;startH=endH;
end
arc=min(floor(t/5)+1,6);kappa=k0*(-1).^(arc-1);r=speed*kappa;
end
