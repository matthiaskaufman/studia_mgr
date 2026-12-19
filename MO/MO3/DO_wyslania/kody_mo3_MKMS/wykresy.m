%% Rysunki do sprawozdania – uruchamiane na końcu Main.m
D.starty = starty.';
D.z = z;
D.fL = Tabela2.f;
D.iglobal = iGlob;
D.ilokal = find(d2 > 0 & (1:numel(d2))' ~= iGlob,1);
D.imaks = find(d2 < 0,1);
D.C = Tabela3{:,:};
D.W = Tabela4{:,:};
D.sciezki = sciezkiSekw;
D.wagiA = wagiA;
D.wagiB = wagiB;
for s = 1:2
    T = wynikiAB{s};
    D.A{s} = T{1:3,:};
    D.B{s} = T{4:5,:};
end
D.scA = sciezkiAB(1:3,:).';
D.scB = sciezkiAB(4:5,:).';

% Siatki do wykresów, bez ponownego uruchamiania solverów.
D.t = linspace(-3,2,501);
[D.X,D.Y] = meshgrid(linspace(-3,2,251),linspace(-1,6,351));
D.Z = lagrange_fun(D.X,D.Y);
D.zg = lagrange_fun(D.t,2-D.t);
D.zh = lagrange_fun(D.t,3-D.t);
G = g(D.X,D.Y);
H = max(0,h(D.X,D.Y));
for i = 1:numel(r)
    D.P{i} = D.Z + r(i)*(G.^2+H.^2);
end
D.wagi3D = [wagiA; wagiB(end,:)];
for i = 1:size(D.wagi3D,1)
    D.PAB{i} = D.Z + D.wagi3D(i,1)*G.^2 + D.wagi3D(i,2)*H.^2;
end

rysuj_wykresy(D);

%% Funkcje wizualizacji
function rysuj_wykresy(D)
    rysuj_rosenbrock3D(D);
    rysuj_poziomice(D);
    rysuj_poziomice_zoom(D);
    for i = 1:size(D.W,1)
        rysuj_powierzchnie(D,i);
    end
    rysuj_blad(D);
    rysuj_trajektorie_AB(D,1);
    rysuj_trajektorie_AB(D,2);
    rysuj_porownanie_A(D);
    rysuj_powierzchnie_AB(D);
end

function nowy_rysunek(nazwa)
    figure('Name',nazwa,'NumberTitle','off','WindowStyle','docked','Color','w');
end

function osie(nazwa,xlab,ylab)
    set(gca,'Color','w','XColor','k','YColor','k','ZColor','k','FontSize',11);
    xlabel(xlab,'Color','k');
    ylabel(ylab,'Color','k','Rotation',0,'HorizontalAlignment','right');
    title(nazwa,'Color','k');
    grid on; box on;
    ax = gca; ax.Toolbar.Visible = 'off';
end

function skala3D()
    zlabel('Funkcja celu','Color','k','Rotation',90);
    colormap(gca,parula(256));
    cb = colorbar; cb.Color = 'k';
    view(45,30);
end

function rysuj_rosenbrock3D(D)
    nowy_rysunek('01 - Rosenbrock 3D');
    surf(D.X,D.Y,D.Z,'EdgeColor','none','FaceAlpha',0.65,'HandleVisibility','off');
    hold on;
    plot3(D.t,2-D.t,D.zg,'k-','LineWidth',2,'DisplayName','g(x)=0');
    plot3(D.t,3-D.t,D.zh,'--','Color',[0.85 0.35 0], ...
        'LineWidth',2,'DisplayName','h(x)=0');
    z = D.z; ig = D.iglobal; il = D.ilokal; im = D.imaks;
    plot3(z(ig,1),z(ig,2),D.fL(ig),'gp','MarkerFaceColor','g', ...
        'MarkerEdgeColor','k','MarkerSize',12,'DisplayName','Min. globalne (war. i bezwar.)');
    plot3(z(il,1),z(il,2),D.fL(il),'yo','MarkerFaceColor','y', ...
        'MarkerEdgeColor','k','MarkerSize',9,'DisplayName','Min. lokalne warunkowe');
    plot3(z(im,1),z(im,2),D.fL(im),'mo','MarkerFaceColor','m', ...
        'MarkerEdgeColor','k','MarkerSize',9,'DisplayName','Maks. lokalne warunkowe');
    osie('Funkcja Rosenbrocka i ograniczenia (f(x) do 600)','x_1','x_2');
    skala3D(); zlabel('f(x)','Color','k','Rotation',90);
    xlim([-3 2]); ylim([-1 6]); zlim([0 600]); caxis([0 600]);
    view(40,38);
    legend('Location','eastoutside','Color','w','TextColor','k');
    hold off;
end

function rysuj_poziomice(D)
    nowy_rysunek('02 - Poziomice i ograniczenia');
    [~,hc] = contour(D.X,D.Y,D.Z,[0.1 1 5 10 25 50 100 250 500 1000 2500 5000]);
    colormap(gca,parula(256));
    hold on;
    hg = plot(D.t,2-D.t,'k-','LineWidth',1.8);
    hh = plot(D.t,3-D.t,'k--','LineWidth',1.8);
    z = D.z; ig = D.iglobal; il = D.ilokal; im = D.imaks;
    h1 = plot(z(ig,1),z(ig,2),'gp','MarkerFaceColor','g','MarkerSize',13);
    h2 = plot(z(il,1),z(il,2),'yo','MarkerFaceColor','y','MarkerSize',9);
    h3 = plot(z(im,1),z(im,2),'mo','MarkerFaceColor','m','MarkerSize',9);
    hf = plot(D.C(:,1),D.C(:,2),'r*','MarkerSize',12);
    h0 = plot(D.starty(:,1),D.starty(:,2),'ko','MarkerFaceColor','k','MarkerSize',7);
    pelna = vertcat(D.sciezki{:});
    hk = plot(pelna(:,1),pelna(:,2),'b.-','LineWidth',1.2);
    hs = plot(D.W(end,2),D.W(end,3),'bs','MarkerSize',9);
    osie('Funkcja Rosenbrocka i ograniczenia','x_1','x_2');
    legend([hc hg hh h0 h1 h2 h3 hf hk hs], ...
        {'Poziomice f(x)','g(x)=0','h(x)=0','Punkty startowe', ...
        'Min. globalne (war. i bezwar.)','Min. lokalne warunkowe','Maks. lokalne warunkowe', ...
        'fmincon (oba starty)','Kara sekwencyjna','Kara r=1000'}, ...
        'Location','eastoutside','Color','w','TextColor','k');
    xlim([-3 2]); ylim([-1 6]); hold off;
end

function rysuj_poziomice_zoom(D)
    nowy_rysunek('03 - Trajektoria kary sekwencyjnej');
    contour(D.X,D.Y,D.Z,[0.5 2 5 8.99 12 20 40 80 150 300 600], ...
        'LineColor',[0.72 0.72 0.72],'HandleVisibility','off');
    hold on;
    plot(D.t,2-D.t,'k-','LineWidth',1.8,'DisplayName','g(x)=0');
    plot(D.starty(1,1),D.starty(1,2),'ko','MarkerFaceColor','k','DisplayName','Start x_0');
    kolory = lines(size(D.W,1));
    kolory(3,:) = [0.1 0.5 0.25];
    for i = 1:size(D.W,1)
        sc = D.sciezki{i};
        plot(sc(:,1),sc(:,2),'.-','Color',kolory(i,:),'LineWidth',1.5, ...
            'DisplayName',sprintf('Iteracje r=%g',D.W(i,1)));
    end
    plot(D.z(D.ilokal,1),D.z(D.ilokal,2),'yo','MarkerFaceColor','y', ...
        'MarkerSize',9,'DisplayName','Min. lokalne (Lagrange)');
    plot(D.C(1,1),D.C(1,2),'r*','MarkerSize',12,'DisplayName','fmincon x_0');
    osie('Kolejne przebiegi kary sekwencyjnej','x_1','x_2');
    xlim([-2.35 -0.75]); ylim([1.65 4.45]);
    legend('Location','eastoutside','Color','w','TextColor','k'); hold off;
end

function rysuj_powierzchnie(D,i)
    r = D.W(i,1); x = D.W(i,2); y = D.W(i,3); F = D.W(i,5);
    nowy_rysunek(sprintf('%02d - Kara r=%g',i+3,r));
    surf(D.X,D.Y,D.P{i},'EdgeColor','none'); hold on;
    hn = plot3(x,y,F,'ro','MarkerSize',10,'MarkerFaceColor','r','MarkerEdgeColor','k');
    hg = plot3(1,1,0,'gs','MarkerSize',10,'MarkerFaceColor','g','MarkerEdgeColor','k');
    osie(sprintf('Funkcja kary, r = %g',r),'x_1','x_2');
    skala3D(); zlabel('F(x,r)','Color','k','Rotation',90);
    xlim([-3 2]); ylim([-1 6]);
    legend([hn hg],{'fminunc','Minimum globalne'},'Location','northeast','Color','w','TextColor','k');
    datatip(hn,'DataIndex',1,'Location','northeast');
    datatip(hg,'DataIndex',1,'Location','northwest'); hold off;
end

function rysuj_blad(D)
    nowy_rysunek('08 - Blad rownosci, kara sekwencyjna');
    loglog(D.W(:,1),D.W(:,6),'-o','LineWidth',1.7,'MarkerSize',7);
    osie('Wplyw wspolczynnika kary na spelnienie rownosci','Wspolczynnik kary r','|g(x)| = |x_1+x_2-2|');
    xlim([0.8 1250]); ylim([5e-4 2]);
end

function rysuj_trajektorie_AB(D,s)
    nazwy = {'x_0','x_{Kontrola}'};
    nowy_rysunek(sprintf('%02d - Trajektorie A i B, start %d',8+s,s));
    wagi = {D.wagiA,D.wagiB}; sciezki = {D.scA,D.scB}; wyniki = {D.A,D.B};
    tytuly = {'A: zmiana wagi rownosci','B: zmiana wagi nierownosci'};
    style = {'-','--',':'};
    for j = 1:2
        subplot(1,2,j);
        contour(D.X,D.Y,D.Z,[1 5 10 25 50 100 250 500], ...
            'LineColor',[0.76 0.76 0.76],'HandleVisibility','off'); hold on;
        plot(D.t,2-D.t,'k-','DisplayName','g(x)=0');
        plot(D.t,3-D.t,'k:','DisplayName','h(x)=0');
        w = wagi{j}; sc = sciezki{j}; W = wyniki{j};
        kolory = [0 0.447 0.741; 0.85 0.325 0.098; 0.494 0.184 0.556];
        for i = 1:size(w,1)
            p = sc{s,i};
            plot(p(:,1),p(:,2),'.','LineStyle',style{i},'Color',kolory(i,:), ...
                'LineWidth',1.9,'MarkerSize',8,'DisplayName',sprintf('rg=%g, rh=%g',w(i,1),w(i,2)));
            plot(W{s}(i,3),W{s}(i,4),'s','Color',kolory(i,:), ...
                'MarkerSize',9-2*i,'MarkerFaceColor','none','LineWidth',1.4,'HandleVisibility','off');
        end
        plot(D.starty(s,1),D.starty(s,2),'ko','MarkerFaceColor','k','DisplayName','Wspolny start');
        plot(1,1,'gp','MarkerFaceColor','g','MarkerEdgeColor','k','MarkerSize',11,'DisplayName','Min. globalne');
        plot(D.z(D.ilokal,1),D.z(D.ilokal,2),'yo','MarkerFaceColor','y','MarkerEdgeColor','k','DisplayName','Min. lokalne');
        osie([tytuly{j} ', start ' nazwy{s}],'x_1','x_2');
        xlim([-3 2]); ylim([-1 6]);
        legend('Location','best','Color','w','TextColor','k','FontSize',9); hold off;
    end
end

function rysuj_porownanie_A(D)
    nowy_rysunek('11 - Proba A, porownanie rozwiazan');
    rg = D.wagiA(:,1); A = D.A;
    kol = [3 4 7 5]; opisy = {'x_1','x_2','|g(x)|','f(x)'};
    for j = 1:4
        subplot(2,2,j);
        semilogx(rg,A{1}(:,kol(j)),'-o','LineWidth',1.5,'DisplayName','Start x_0'); hold on;
        semilogx(rg,A{2}(:,kol(j)),'--s','LineWidth',1.5,'DisplayName','Start x_{Kontrola}');
        if j<=2
            yline(D.z(D.ilokal,j),'k--','DisplayName','Min. lokalne');
            yline(D.z(D.iglobal,j),'k:','DisplayName','Min. globalne');
        end
        osie(['Proba A: ' opisy{j}],'\rho_g',opisy{j});
        xlim([8 1250]);
        if j==1
            ylim([-2.2 1.3]);
        elseif j==2
            ylim([0.7 4.3]);
        elseif j==3
            set(gca,'YScale','log');
            ylim([1e-9 1]);
        else
            ylim([-0.4 10]);
        end
        legend('Location','best','Color','w','TextColor','k','FontSize',9); hold off;
    end
end

function rysuj_powierzchnie_AB(D)
    nowy_rysunek('12 - Powierzchnie dla rozdzielonych wag');
    for i = 1:size(D.wagi3D,1)
        subplot(2,2,i);
        surf(D.X,D.Y,D.PAB{i},'EdgeColor','none','FaceAlpha',0.8); hold on;
        % A1-A3 oraz B2; B1 ma te same wagi co A3.
        if i<=3
            a = D.A; k = i;
        else
            a = D.B; k = 2;
        end
        hn = plot3(a{1}(k,3),a{1}(k,4),a{1}(k,6),'ro', ...
            'MarkerSize',9,'MarkerFaceColor','r','MarkerEdgeColor','k');
        hk = plot3(a{2}(k,3),a{2}(k,4),a{2}(k,6),'gs', ...
            'MarkerSize',9,'MarkerFaceColor','g','MarkerEdgeColor','k');
        osie(sprintf('rg=%g, rh=%g',D.wagi3D(i,1),D.wagi3D(i,2)),'x_1','x_2');
        skala3D(); zlabel('\Phi(x)','Color','k','Rotation',90);
        xlim([-3 2]); ylim([-1 6]);
        legend([hn hk],{'Start x_0','Start x_{Kontrola}'},'Location','northeast','Color','w','TextColor','k','FontSize',8);
        hold off;
    end
end
