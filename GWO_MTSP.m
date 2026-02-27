tic
clear
clc
%% 输入数据
dataset=importdata('wx.txt'); 
% dataset=importdata('bays29.txt');                    %数据中，每一列的含义分别为[序号，x坐标，y坐标]
% dataset=importdata('att48.txt');                    %数据中，每一列的含义分别为[序号，x坐标，y坐标]
% dataset=importdata('st70.txt');                    %数据中，每一列的含义分别为[序号，x坐标，y坐标]
% dataset=importdata('gr96.txt');                    %数据中，每一列的含义分别为[序号，x坐标，y坐标]
%% test

% besttour=importdata('bays29tour.txt');
% besttour = besttour';
% besttour = {besttour};
% bestRP = {besttour};

%%
x = dataset(:,2);                                     % x坐标  
y = dataset(:,3);                                     % y坐标  
weights = dataset(:,4);                              % 第四列为物品重量  
vertexs = dataset(:,2:3);                            % 提取城市的x和y坐标
n=size(dataset,1);                                  %城市数目
m=6;                                                %旅行商数目
start=6;
h=pdist(vertexs);                                   %计算各个城市之间的距离，一共有1+2+......+(n-1)=n*(n-1)/2个
dist=squareform(h);                                 %将各个城市之间的距离转换为n行n列的距离矩阵
%% 灰狼算法参数设置
NIND=50;                                            %灰狼个体数目
MAXGEN=200;                                         %最大迭代次数
k=m;                                                %移除相邻路径的数目
%% 初始化种群
population=init_pop(NIND,n,m,start);
init_obj=obj_function(population,n,m,start,dist,weights);   %初始种群目标函数值
%% 灰狼优化
gen=1;                                              %计数器
best_alpha=zeros(MAXGEN,n+m-1);                     %记录每次迭代过程中全局最优灰狼个体
best_obj=zeros(MAXGEN,1);                           %记录每次迭代过程中全局最优灰狼个体的目标函数值

alpha_individual=population(1,:);                   %初始灰狼α个体
alpha_obj=init_obj(1);                              %初始灰狼α的目标函数值
beta_individual=population(2,:);                    %初始灰狼β个体
beta_obj=init_obj(2);                               %初始灰狼β的目标函数值
delta_individual=population(3,:);                   %初始灰狼δ个体
delta_obj=init_obj(3);                              %初始灰狼δ的目标函数值
while gen<=MAXGEN
    obj=obj_function(population,n,m,start,dist,weights);    %计算灰狼种群目标函数值
    %% 确定当前种群中的灰狼α个体、灰狼β个体和灰狼δ个体
    for i=1:NIND
        %更新灰狼α个体
        if obj(i,1)<alpha_obj
            alpha_obj=obj(i,1);
            alpha_individual=population(i,:);
        end
        %更新灰狼β个体
        if obj(i,1)>alpha_obj && obj(i,1)<beta_obj
            beta_obj=obj(i,1);
            beta_individual=population(i,:);
        end
        %更新灰狼δ个体
        if obj(i,1)>alpha_obj && obj(i,1)>beta_obj && obj(i,1)<delta_obj
            delta_obj=obj(i,1);
            delta_individual=population(i,:);
        end
    end
    %% 更新当前种群中灰狼个体的位置
    for i=1:NIND
        r=rand;
        individual=population(i,:);                 %第i个灰狼个体
        %概率更新灰狼个体位置
        if r<=1/3
            new_individual=cross(individual,alpha_individual,n);
        elseif r<=2/3
            new_individual=cross(individual,beta_individual,n);
        else
            new_individual=cross(individual,delta_individual,n);
        end
        population(i,:)=new_individual;             %更新第i个灰狼个体
    end
    % 局部搜索操作
%     if rand<0.2&&gen>round(MAXGEN/10)
        [alpha_individual,alpha_obj]=LocalSearch(alpha_individual,n,m,k,start,dist,weights);
%         [beta_individual,beta_obj]=LocalSearch(beta_individual,n,m,k,start,dist,weights);
%         [delta_individual,delta_obj]=LocalSearch(delta_individual,n,m,k,start,dist,weights);
%     end
    %% 记录全局最优灰狼个体
    best_alpha(gen,:)=alpha_individual;             %记录全局最优灰狼个体
    best_obj(gen,1)=alpha_obj;                      %记录全局最优灰狼个体的目标函数值
    %% 打印当前代数全局最优解
    disp(['第',num2str(gen),'代最优解的目标函数值：',num2str(alpha_obj)]);
    %% 更新计数器
    gen=gen+1;                                      %计数器加1
end
%% 打印每次迭代的全局最优灰狼个体的目标函数值变化趋势图
figure;
plot(best_obj,'LineWidth',2);
title('优化过程')
xlabel('迭代次数');
ylabel('行走总距离');
%% 将全局最优灰狼个体解码为旅行商行走路线方案
bestRP=decode(alpha_individual,n,m,start);          %将全局最优灰狼个体解码为旅行商行走方案
[bestTD,bestETD,bestMETD]=travel_distance(bestRP,dist,weights);   %全局最优灰狼个体的目标函数值
%% 画出最终行走路线图
toc
draw_Best(bestRP,vertexs,start);
%%
%% 计算所有旅行商的行走总距离、每个旅行商的行走距离、以及各旅行商的行走距离的最大值
%输入RP：              旅行商行走路线方案
%输入dist：            距离矩阵
%输出sumTD：           所有旅行商的行走总距离
%输出everyTD：         每个旅行商的行走距离
%输出maxETD：          everyTD中的最大值
% 主程序运行（优化主循环）……  

% ============================  
% 输出最终结果  
% ============================  
% 解码最终的全局最优灰狼个体  
fprintf('最终最优解的目标函数值：%f\n', best_obj(end));  

bestRP = decode(alpha_individual, n, m, start);  % 解码为行走方案  
 

% 打印最终结果：各旅行商载重  
% fprintf('最终各旅行商的载重量：\n');  
for i = 1:m  
    elem = bestRP{i};
    a=0;
    [sumTD, b, maxETD, totalWeightCost, valid] = travel_distance(bestRP, dist, weights);
    for idx = 1:numel(elem)
       a=dataset(elem(idx),4)+a;
    end
    fprintf('旅行商 %d 的载重：%f\n', i, a);  
end
%%
function [sumTD, everyTD, maxETD, totalWeightCost, valid] = travel_distance(RP, dist, weights)  
    m = size(RP, 1);                       % 旅行商数量  
    everyTD = zeros(m, 1);                 % 每个旅行商的行走距离  
    eachWeight = zeros(m, 1);              % 每个旅行商负责的物品总重量  
    valid = true;                          % 是否有效解的标记（默认有效）  

    for i = 1:m  
        route = RP{i};                    % 旅行商的行走路线  
        everyTD(i) = route_length(route, dist);  % 每个旅行商的行走距离  
        eachWeight(i) = sum(weights(route));    % 累加路线中的物品重量  

        % 检查是否超出最大承载重量约束  
        if eachWeight(i) > 200
            valid = false;                 % 标记此解无效  
        end  
    end  

    % 路线距离组件  
    sumTD = sum(everyTD);                  % 总旅行商距离  
    maxETD = max(everyTD);                 % 单个旅行商的最大距离  

    
     
    totalWeightCost = sumTD ;   

    % 如果无效解（超重），添加一个惩罚值  
    if ~valid  
        totalWeightCost = 1e6;  % 使用一个非常大的罚值，表示不可行解  
    end  
end
%%
%% 找出城市i所在的路径,以及所在路径的序号
%输入visit：       城市编号
%输入RP：          当前行走方案
%输出route：       城市visit在RP中所在的路线
%输出rindex：      城市visit在RP中所在的路线序号
function [route,rindex]=tour(visit,RP)
m=size(RP,1);
for i=1:m
    r=RP{i};
    fv=find(r==visit,1,'first');   
    if ~isempty(fv)
        route=r;
        rindex=i;
        break;
    end
end
end
%%
%% 从visit所在的路径中移除包含visit在内的连续l个城市
%输入l：               要从该路径移除城市的数目
%输入visit：           从该路径移除的城市
%输入route：           visit所在的路径
%输入start：           起（终）点城市
%输出Rroute：          从当前路径中连续移除l个城市的集合
function Rroute=String(l,visit,route,start)
r_copy=route;                               %复制路径
r_copy(r_copy==start)=[];                   %将start从r_copy中删除
lr=numel(r_copy);                           %r_copy中城市数目
findv=find(r_copy==visit,1,'first');        %找出visit在r_copy中的位置
vLN=findv-1;                                %visit左侧的元素个数
vRN=lr-findv;                               %visit右侧的元素个数
%如果vLN小
if vLN<=vRN
    if vRN<l-1
        nR=floor(l-1-vLN+rand*(vRN-l+1+vLN));
        nL=l-1-nR;                          %visit左侧要移除元素的数目
    end
    if (vLN<=l-1)&&(vRN>=l-1)
        nR=floor(l-1-vLN+rand*(vLN));
        nL=l-1-nR;                          %visit左侧要移除元素的数目
    end
    if vLN>l-1
        nR=floor(rand*vLN);                 %visit右侧要移除元素的数目
        nL=l-1-nR;                          %visit左侧要移除元素的数目
    end
    r_copy=r_copy(findv-nL:findv+nR);       %随机删除包括visit在内的连续l个城市
end
%如果vRN小
if vLN>vRN
    if vLN<l-1
        nL=floor(l-1-vRN+rand*(vLN-l+1+vRN));
        nR=l-1-nL;                          %visit右侧要移除元素的数目
    end
    if (vRN<=l-1)&&(vLN>=l-1)
        nL=floor(l-1-vRN+rand*(vRN));
        nR=l-1-nL;                          %visit右侧要移除元素的数目
    end
    if vRN>l-1
        nL=floor(rand*vRN);                 %visit左侧要移除元素的数目
        nR=l-1-nL;                          %visit右侧要移除元素的数目
    end
    r_copy=r_copy(findv-nL:findv+nR);       %随机删除包括visit在内的连续l个城市
end
Rroute=r_copy;       
end
%%
%% 计算一条路线总距离
%输入route：            一条路线
%输入dist：             距离矩阵
%输出len：              该条路线总距离
function len=route_length(route,dist)
n=numel(route);         %这条路线所经过城市的数目，包含起点和终点城市
len=0;
for k=1:n-1
    i=route(k);
    j=route(k+1);
    len=len+dist(i,j);
end
end
%%
%% 修复函数，依次将removed中的城市插回到行走方案中
%先计算removed中各个城市插回当前解中所产生的“插入成本”，然后再从上述各个城市中
%找出一个遗憾值(即插入成本第2小-入成本第1小)最大的城市插回，反复执行，直到全部插回
%输入removed：     被移除城市的集合
%输入sdestroy：    破坏后的行走路线方案
%输入dist：        距离矩阵
%输出srepairc：    修复后的行走方案
function srepair = repair(removed, sdestroy, dist, weights)  
    srepair = sdestroy;  % 初始将破坏后的解赋值给修复解  

    while ~isempty(removed)  
        [~, ~, maxETD] = travel_distance(srepair, dist, weights);  % 计算当前最大距离  
        nr = numel(removed);               % 被移除城市数  
        ri = zeros(nr, 1);                 % 存储各城市最优插回路径  
        rid = zeros(nr, 1);                % 存储插入后的遗憾值  
        m = size(srepair, 1);              % 当前解中旅行商的数量  

        % 遍历 removed 集合，计算插入选项  
        for i = 1:nr  
            visit = removed(i);            % 当前要插入的城市  
            dec = [];                      % 插入成本数组  
            ins = [];                      % 可插入路径的序号数组  

            % 遍历旅行商路径，尝试插入  
            for j = 1:m  
                route = srepair{j};        % 当前路径  
                [newRoute, deltaC] = insRoute(visit, route, dist, maxETD); % 插入成本计算  

                % 检查插入后的重量约束  
                routeWeight = sum(weights(newRoute));  
                if routeWeight <= 200      % 如果插入后满足重量约束，加入候选列表  
                    dec = [dec; deltaC];  
                    ins = [ins; j];  
                end  
            end  

            % 如果所有路径都无法插入，则跳过当前城市  
            if isempty(dec)  
                ri(i) = -1;  % 标记为无效插入  
                rid(i) = -inf;  % 遗憾值设为无效值  
            else  
                [sd, sdi] = sort(dec);         % 插入成本排序  
                insc = ins(sdi);               % 排序后对应路径序号  
                ri(i) = insc(1);               % 更新最优插回路径  

                % 计算遗憾值  
                if numel(dec) > 1  
                    rid(i) = sd(2) - sd(1);    % 遗憾值是第二小成本 - 第一个成本  
                else  
                    rid(i) = sd(1);            % 如果只有一个插入选项，直接用其成本  
                end  
            end  
        end  

        % 如果无法为任何城市找到合法插入路径，则跳出循环  
        if all(ri == -1)  
            break;  
        end  

        % 找到遗憾值最大的城市的索引  
        [~, firIns] = max(rid);  

        % 如果 `firIns` 不合法（无有效遗憾值），跳过剩余部分  
        if ri(firIns) == -1 || firIns < 1 || firIns > numel(ri)  
            warning('无法找到有效的插入点。跳过迭代。');  
            break;  
        end  

        rIns = ri(firIns);  % 插入路径序号  

        % 检查 rIns 是否有效  
        if rIns < 1 || rIns > m  
            warning('无效的插入路径索引 rIns。跳过插入。');  
            continue;  
        end  

        % 插回城市，并从移除集合中删除  
        srepair{rIns} = insRoute(removed(firIns), srepair{rIns}, dist, maxETD);  
        removed(firIns) = [];  % 从移除集合中删除当前城市  
    end  
end
%%
%% Adjacent String Removal根据当前解的情况，会从k条临近路径中的每条路径中移除l个城市
%输入RP：              旅行商行走路线方案
%输入k：               移除相邻路径的数目
%输入n：               城市数目
%输入m：               旅行商数目
%输入start：           起（终）点城市
%输入dist：            距离矩阵
%输出removed：         被移出的城市集合
%输出sdestroy：        移出removed中的城市后的RP
function [removed,sdestroy]=remove(RP,n,m,k,start,dist)
avgt=floor((n-1)/m);                        %平均每条路线上的城市数目
removed=[];                                 %被移除城市的集合
T=[];                                       %被破坏路径的集合
iseed=ceil(rand*(n-1));                     %从当前解中随机选出要被移除的城市
lst=adj(start,iseed,dist);                  %与iseed距离由小到大的排序数组
for i=1:numel(lst)
    if numel(T)<k
        [r,rindex]=tour(lst(i),RP);         %找出城市lst(i)所在路径的序号
        fr=find(T==rindex,1,'first');       %在破坏路径集合中查找是否有该路径
        %如果要破坏的路径不在T中
        if isempty(fr)
            lmax=min(numel(r)-2,avgt);              %从当前路线中最多移除的城市数目
            %只有当当前路线至少经过一个城市时（不包括起点和终点），才考虑移除城市
            if lmax>=1
                l=randi([1,lmax],1,1);              %计算在该条路径上移除的城市的数目
%                 l=round(randi([1,lmax],1,1)/3);              %计算在该条路径上移除的城市的数目
                Rroute=String(l,lst(i),r,start);    %从路径r中移除包含lsr(i)在内的l个连续的城市
                removed=[removed Rroute];           %将Rroute添加到removed中
                T=[T rindex];                       %将破坏的路径添加到T中
            end
        end
    else
        break;
    end
end
%% 将removed中的城市从RP中移除
sdestroy=dealRemove(removed,RP);
end
%%
%% 计算一个种群的目标函数值
%输出population：      灰狼种群
%输入n：               城市数目
%输入m：               旅行商数目
%输入start：           起（终）点城市
%输入dist：            距离矩阵
%输出obj：             灰狼种群的目标函数值
function obj = obj_function(population, n, m, start, dist, weights)  
    NIND = size(population, 1);                   % 种群数量  
    obj = zeros(NIND, 1);                         % 初始化种群目标值  

    for i = 1:NIND  
        individual = population(i, :);            % 第 i 个灰狼个体  
        RP = decode(individual, n, m, start);     % 解码为路线方案  
        [~, ~, ~, totalWeightCost, valid] = travel_distance(RP, dist, weights); % 目标函数计算  

        if ~valid  
            totalWeightCost = 1e6;  % 对无效解设置大目标值作为惩罚  
        end  

        obj(i) = totalWeightCost;                 % 记录总目标值  
    end  
end
%%
%% 局部搜索函数
%输出individual：      灰狼个体
%输入n：               城市数目
%输入m：               旅行商数目
%输入k：               移除相邻路径的数目
%输入start：           起（终）点城市
%输入dist：            距离矩阵
%输出individual：      局部搜索后的灰狼个体
%输出ind_obj：         局部搜索后的灰狼个体的目标函数值
function [individual,ind_obj] = LocalSearch(individual, n, m, k, start, dist, weights)  
    alpha_RP = decode(individual, n, m, start);                      % 灰狼方案  
    [~,~,~,alpha_TD1] = travel_distance(alpha_RP, dist, weights);    % 计算初始目标值  
    [removed1,sdestroy1] = remove(alpha_RP, n, m, k, start, dist);   % 局部破坏  
    s_alpha = repair(removed1, sdestroy1, dist,weights);                     % 局部修复  
    [~,~,~,alpha_TD2] = travel_distance(s_alpha, dist, weights);     % 修复后的目标值  
    
    % 判断是否接受新解  
    if alpha_TD2 < alpha_TD1  
        individual = change(s_alpha);      % 更新个体  
    end  
    ind_obj = obj_function(individual, n, m, start, dist, weights); % 重新计算目标值  
end
%%
%% 计算将当前城市插回到当前路线中“插入成本”最小的位置
%输入visit         待插入城市
%输入route：       一条行走路线
%输入dist：        距离矩阵
%输出newRoute：    将visit插入到当前路线最佳位置后的行走路线
%输出deltaC：      将visit插入到当前路线最佳位置后的插入成本
function [newRoute,deltaC]=insRoute(visit,route,dist,maxETD)
start=route(1);                             %起（终）点城市
rcopy=route;                                %复制路线
rcopy(rcopy==start)=[];                     %将start从rcopy中删除
lr=numel(route)-2;                          %除去起点城市和终点城市外，当前路径上的城市数目
%先将城市插回到增量最小的位置
rc0=[];                                     %记录插入城市后符合约束的路径
delta0=[];                                  %记录插入城市后的增量
for i=1:lr+1
    if i==lr+1
        rc=[start,rcopy,visit,start];
    elseif i==1
        rc=[start,visit,rcopy,start];
    else
        rc=[start,rcopy(1:i-1),visit,rcopy(i:end),start];
    end
    rc0=[rc0;rc];                           %将路径存储到rc0，其中rc0与delta0对应
    alen=route_length(rc,dist);
    dif=alen-maxETD;                        %计算插入成本
    delta0=[delta0;dif];                    %将插入成本存储到delta0
end
[deltaC,ind]=min(delta0);
newRoute=rc0(ind,:);
end
%%
%% 初始化灰狼种群
%输入NIND：            种群数目
%输入n：               城市数目
%输入m：               旅行商数目
%输入start：           起（终）点城市
%输出population：      灰狼种群
function population = init_pop(NIND, n, m, start)  
    len = n - 1 + m;                       % 修正种群每个个体编码长度  
    population = zeros(NIND, len);         % 初始化种群矩阵  
    for i = 1:NIND  
        population(i, :) = encode(n, m, start); % 确保种群每个个体大小一致  
    end  
end
%%
%% 根据城市数目、旅行商数目以及起（终）点城市编码出灰狼个体
%输入n：               城市数目
%输入m：               旅行商数目
%输入start：           起（终）点城市
%输出individual：      灰狼个体
function individual = encode(n, m, start)  
    %% 第一部分：城市顺序编码  
    part1 = randperm(n);               % 城市的随机顺序  
    part1(part1 == start) = [];        % 去掉起点城市  

    %% 第二部分：每个旅行商访问城市数量  
    part2 = zeros(1, m);               % 初始化旅行商任务  
    for i = 1:m  
        if i == 1  
            part2(i) = randi([1, n - 1 - (m - 1)], 1); % 第一段任务长度  
        elseif i == m  
            part2(i) = n - 1 - sum(part2);            % 最后一段任务长度  
        else  
            part2(i) = randi([1, n - 1 - (m - i) - sum(part2)], 1); % 中间任务长度  
        end  
    end  

    %% 合并为个体  
    individual = [part1, part2];       % 将两个部分合并为灰狼个体  
end 
%%
%% 画出旅行商行走路线方案路线图
%输入RP：              旅行商行走路线方案
%输入vertexs：         各个城市的横纵坐标
%输入start：           起（终）点城市
function draw_Best(RP,vertexs,start)
start_v=vertexs(start,:);                       %起点城市坐标
m=size(RP,1);                                   %旅行商数目
figure
hold on;box on
% title('最优行走方案路线图')
hold on;
C=hsv(m);
for i=1:size(vertexs,1)
    text(vertexs(i,1)+0.5,vertexs(i,2),num2str(i));
end
for i=1:m
    route=RP{i};            %第i个旅行商的行走路线
    len=numel(route);       %第i个旅行商所访问的城市数目（包括起点和终点城市）
    fprintf('%s','旅行商',num2str(i),'：');
    for j=1:len-1  
        fprintf('%d->',route(j));
        c_pre=vertexs(route(j),:);
        c_lastone=vertexs(route(j+1),:);
        if i == 1
        plot([c_pre(1),c_lastone(1)],[c_pre(2),c_lastone(2)],'-','color','b','linewidth',2);
        end
        if i == 2
        plot([c_pre(1),c_lastone(1)],[c_pre(2),c_lastone(2)],'-','color','r','linewidth',2);
        end
        if i == 3
        plot([c_pre(1),c_lastone(1)],[c_pre(2),c_lastone(2)],'-','color','k','linewidth',2);
        end
        if i == 4
        plot([c_pre(1),c_lastone(1)],[c_pre(2),c_lastone(2)],'-','color','[0.4660 0.6740 0.1880]','linewidth',2);
        end
        if i == 5
        plot([c_pre(1),c_lastone(1)],[c_pre(2),c_lastone(2)],'-','color','[0.9290 0.6940 0.1250]','linewidth',2);
        end
        if i == 6
        plot([c_pre(1),c_lastone(1)],[c_pre(2),c_lastone(2)],'-','color','[0.1290 0.6940 0.5250]','linewidth',2);
        end

    end
    fprintf('%d',route(end));
    fprintf('\n');
end
plot(vertexs(:,1),vertexs(:,2),'ro','linewidth',1);hold on;
plot(start_v(1,1),start_v(1,2),'s','linewidth',2,'MarkerEdgeColor','b',...
    'MarkerFaceColor','b','MarkerSize',10);
xlabel('x方向')
ylabel('y方向')
end
%%
%% 对灰狼个体进行解码，解码为旅行商行走路线方案
%输入individual：      灰狼个体
%输入n：               城市数目
%输入m：               旅行商数目
%输入start：           起（终）点城市
%输出RP：              旅行商行走路线方案
function RP=decode(individual,n,m,start)
RP=cell(m,1);                       %初始化m条行走路线
part1=individual(1:n-1);            %提取城市排序序列
part2=individual(n:(n+m-1));        %提取各个旅行商所访问城市的数目
for i=1:m
    if i==1
        left=1;                     %在part1中，第i个旅行商访问城市的序号，即从start出发前往的下一个城市在part1中的序号
        right=part2(i);             %在part1中，第i个旅行商访问城市的序号，即返回至start的前一个城市在part1中的序号
        route=[start,part1(left:right),start];  %将start添加到这条路线的首末位置
    else
        left=sum(part2(1:(i-1)))+1; %在part1中，第i个旅行商访问城市的序号，即从start出发前往的下一个城市在part1中的序号，
                                    %（把前面几个走过的加起来再+1）
        right=sum(part2(1:i));      %在part1中，第i个旅行商访问城市的序号，即返回至start的前一个城市在part1中的序号
        route=[start,part1(left:right),start];  %将start添加到这条路线的首末位置
    end
    RP{i,1}=route;
end
end
%%
%% 将移除集合中的元素从当前解中移除
%输入removed：         被移出的城市集合
%输入RP：              旅行商行走路线方案
%输出sdestroy：        移出removed中的城市后的RP
function sdestroy=dealRemove(removed,RP)
%% 将removed中的城市从VC中移除
sdestroy=RP;                %移出removed中的城市后的RP
nre=length(removed);        %最终被移出城市的总数量
m=size(RP,1);               %旅行商数目
for i=1:m
    route=RP{i};
    for j=1:nre
        findri=find(route==removed(j),1,'first');
        if ~isempty(findri)
            route(route==removed(j))=[];
        end
    end
    sdestroy{i}=route;
end
sdestroy=deal_rp(sdestroy);
end
%%
%% 根据RP整理出fRP，将RP中空的行走路线删除
%输入RP：          行走路线方案
%输出FRP：         删除空路线后的RP
%输出m：           旅行商数目
function [FRP,m]=deal_rp(RP)
RP(cellfun(@isempty,RP))=[];  %删除cell数组中的空元胞
FRP=RP;                       %将RP赋值给fRP
m=size(FRP,1);                %新方案中所需旅行商的数目
end
%%
%% 对两个灰狼个体进行交叉操作
%输入individual1：     灰狼个体1
%输入individual2：     灰狼个体2
%输入n：               城市数目
%输出individual1：     交叉后的灰狼个体1
%输出individual2：     交叉后的灰狼个体2
function [individual1,individual2]=cross(individual1,individual2,n)
cities_ind1=individual1(1:n-1); %灰狼个体1的中城市序列
cities_ind2=individual2(1:n-1); %灰狼个体2的中城市序列
L=n-1;                          %灰狼个体中城市序列数目
while 1
    r1=randsrc(1,1,[1:L]);
    r2=randsrc(1,1,[1:L]);
%     r1=41;
%     r2=40;
    if r1~=r2
        s=min([r1,r2]);
        e=max([r1,r2]);
        a0=[cities_ind2(s:e),cities_ind1];
        b0=[cities_ind1(s:e),cities_ind2];
        for i=1:length(a0)
            aindex=find(a0==a0(i));
            bindex=find(b0==b0(i));
            if length(aindex)>1
                a0(aindex(2))=[];
            end
            if length(bindex)>1
                b0(bindex(2))=[];
            end
            if i==length(cities_ind1)
                break
            end
        end
        cities_ind1=a0;
        cities_ind2=b0;
        break
    end
end
individual1(1:n-1)=cities_ind1;     %更新灰狼个体1的中城市序列
individual2(1:n-1)=cities_ind2;     %更新灰狼个体2的中城市序列
end
%%
%% 行走方案与灰狼个体之间进行转换
%输入RP：          旅行商行走路线方案
%输出individual：  灰狼个体
function individual=change(RP)
m=size(RP,1);                   %旅行商数目
individual=[];
lr=zeros(1,m);                  %每个旅行商所服务的城市数目
for i=1:m
    route=RP{i};
    start=route(1);
    route(route==start)=[];
    lr(i)=numel(route);
    individual=[individual,route];
end
individual=[individual,lr];
end
%%
%% 与iseed距离由小到大的排序数组
%输入start：           起（终）点城市
%输入iseed：           种子城市
%输入dist：            距离矩阵
%输出lst：             与iseed距离由小到大的排序数组
function lst=adj(start,iseed,dist)
di=dist(iseed,:);           %iseed与其他城市的距离数组
di(start)=inf;              %将iseed与起点start的距离设为无穷大
[~,lst]=sort(di);           %对di从小到大排序
end