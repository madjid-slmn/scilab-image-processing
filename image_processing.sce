//SELMANE Madjid
//M1IBD
//82505033
//Projet traitement d'images sur scilab

clc;
clear;
close;

atomsLoad("IPCV");

// ===== Definition des fonctions =====

function update_button_positions(handles, scroll_value)
    button_list = handles.button_list;
    offset = scroll_value * 0.01;
    
    for i = 1:length(button_list)
        btn_info = button_list(i);
        new_y = btn_info.y_base + offset;
        
        if new_y >= 0.05 & new_y <= 0.95 then
            btn_info.handle.Position = [0.71, new_y, 0.25, 0.08];
            btn_info.handle.Visible = "on";
        else
            btn_info.handle.Visible = "off";
        end
    end
endfunction

function scroll_panel(handles)
    scroll_value = get(handles.slider_scroll, "Value");
    scroll_offset = (100 - scroll_value) * 2.9;
    update_button_positions(handles, scroll_offset);
endfunction

function pb_select_callback(handles)
    a = uigetfile("*");
    b = imread(a);
    handles.b = b;
    handles.current_image = b;
    imshow(b);
    disp("Image chargée et affichée !");
    handles = resume(handles);
endfunction

function pb_reset_callback(handles)
    if ~isfield(handles,"b") then
        disp("Aucune image chargée !");
        return;
    end
    
    handles.current_image = handles.b;
    
    // supprimer les axes d'image 
    try
        delete(handles.Axes);
    end
    
    handles.Axes = newaxes();
    handles.Axes.margins = [0 0 0 0];
    handles.Axes.axes_bounds = [0.01, 0.05, 0.68, 0.90];

    imshow(handles.b);
    
    disp("Image originale restaurée !");
    handles = resume(handles);
endfunction

// sauvegarder l'image-------------------------------------------------
function pb_save_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image à sauvegarder !");
        messagebox("Aucune image à sauvegarder !", "Erreur", "error");
        return;
    end
    
    [filename, path] = uiputfile(["*.png"], pwd(), "Sauvegarder l image");
    
    if filename == "" then
        disp("Sauvegarde annulée.");
        return;
    end
    
    filename = strsubst(filename, ".png", "");
    filename = strsubst(filename, ".PNG", "");
    fullpath_no_ext = path + filesep() + filename;
    fullpath_display = fullpath_no_ext + ".png";
    
    try
        fig_temp = scf();
        fig_temp.figure_size = [800, 800];
        clf();
        imshow(handles.current_image);
        a = gca();
        a.margins = [0 0 0 0]; 
        a.axes_bounds = [0 0 1 1]; 
        a.tight_limits = "on";
        
        // Sauvegarder
        xs2png(fig_temp, fullpath_no_ext);
        delete(fig_temp);
        
        disp("=================================");
        disp("Image sauvegardée : " + fullpath_display);
        disp("=================================");
        messagebox("Image sauvegardée : " + fullpath_display, "Succès", "info");
    catch
        err = lasterror();
        disp("Erreur : " + err);
        messagebox("Erreur lors de la sauvegarde !", "Erreur", "error");
    end
endfunction

// conversion couleur vers gris--------------------------------------
function pb_rgb2gray_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        c = rgb2gray(img);
    else
        c = img;  
        disp("Image déjà en niveaux de gris !");
    end
    
    handles.current_image = c;
    imshow(c);
    handles = resume(handles);
endfunction
// conversion couleur vers HSV----------------------------
function pb_rbg2hsv_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    if size(img, 3) == 3 then
        d = rgb2ntsc(img);
    else
        disp("Image en niveaux de gris, conversion impossible !");
        return;
    end
    
    handles.current_image = d;
    imshow(d);
    handles = resume(handles);
endfunction

////  convertir vers image négative-------------------------------------------
function pb_imageNegtive_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    e = imcomplement(handles.current_image);
    handles.current_image = e;
    imshow(e);
    handles = resume(handles);
endfunction

//Applique un filtre passe-haut---------------------------------
function pb_HighPassFilter_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    if size(img, 3) == 3 then
        img = rgb2gray(img);
    end
    
    mask1 = [-1,-1,-1,-1,8,-1,-1,-1,-1]/9;
    highpainim = imfilter(img, mask1);
    
    handles.current_image = highpainim;
    imshow(highpainim);
    handles = resume(handles);
endfunction

// Ajouter du bruit sel et poivre---------------------------------
function pb_SaltandPepper_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    if size(img, 3) == 3 then
        img = rgb2gray(img);
    end
    
    pepper = imnoise(img, "salt & pepper", 0.05);
    handles.current_image = pepper;
    imshow(pepper);
    handles = resume(handles);
endfunction

//ajouter du bruit gaussien----------------------------------
function pb_gaussianNoise_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end

    img = handles.current_image;
    if size(img, 3) == 3 then
        img = rgb2gray(img);
    end

    gaussian = imnoise(img, "gaussian", 0, 0.01);

    handles.current_image = gaussian;
    imshow(gaussian);
    handles = resume(handles);
endfunction



// // Histogramme + dynamique------------------------------
function pb_hist_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img,3) == 3 then
        img = rgb2gray(img);  
    end
    
    img = uint8(img * 255);  
    hist = zeros(256,1); 
    [n1, n2] = size(img); 
    
    // Calcul de l'histogramme
    for i = 1:n1
        for j = 1:n2
            v = min(max(double(img(i,j)), 1), 256); 
            hist(v) = hist(v) + 1;
        end
    end
    
    // Affichage de l'histogramme
    f2 = figure("figure_name","Histogramme","Position",[950 100 450 350]);
    bar(hist);
    title("Histogramme");
    
    // Calcul de la dynamique 
    valmin = double(min(img(:)));
    valmax = double(max(img(:)));
  
    
    // Tracer les lignes de dynamique 
    ymax = max(hist); 
    xpoly([valmin, valmin], [0, ymax], "lines");  
    e = gce(); e.foreground = color("green"); e.line_style = 5;
    xpoly([valmax, valmax], [0, ymax], "lines");  
    e = gce(); e.foreground = color("red"); e.line_style = 5;
endfunction


//// Rotation 90°----------------------------------------
function pb_rotation_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        // rotation de 90° = transpose + flip
        img_rotated(:,:,1) = img(:, $:-1:1, 1)';
        img_rotated(:,:,2) = img(:, $:-1:1, 2)';
        img_rotated(:,:,3) = img(:, $:-1:1, 3)';
    else
        
        img_rotated = img(:, $:-1:1)';
    end
    
    handles.current_image = img_rotated;
    imshow(img_rotated);
    disp("Rotation 90° appliquée !");
    handles = resume(handles);
endfunction

// Rotation  avec choix d'angle-------------------------------------------

function pb_rotation_angle_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end

    angle_str = x_dialog("Entrez langle de rotation (en degrés) :", "45");
    
    if angle_str == [] then
        disp("Opération annulée.");
        return;
    end

    angle_deg = evstr(angle_str);

    img_rotated = imrotate(handles.current_image, angle_deg);
    
    handles.current_image = img_rotated;
    imshow(img_rotated);
    disp("Rotation de " + string(angle_deg) + "° appliquée");
    handles = resume(handles);
endfunction

// flip vertical------------------------------------------------------
function pb_flip_vertical_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img_flip = img($:-1:1, :, :);
    else
        img_flip = img($:-1:1, :);
    end
    
    handles.current_image = img_flip;
    imshow(img_flip);
    handles = resume(handles);
endfunction

//flip horizontal----------------------------------------
function pb_flip_horizontal_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img_flip = img(:, $:-1:1, :);
    else
        img_flip = img(:, $:-1:1);
    end
    
    handles.current_image = img_flip;
    imshow(img_flip);
    handles = resume(handles);
endfunction

// cisaillement image----------------------------------------------
function pb_cisaillement_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    [n1, n2, n3] = size(img);
    
    if n3 == 0 then n3 = 1; end 
    
    shear_factor = 0.3;
    new_n2 = n2 + round(n1 * shear_factor);
    
    if n3 == 1 then
        img_shear_temp = zeros(n1, new_n2);
        for i = 1:n1
            offset = round(i * shear_factor);
            img_shear_temp(i, offset+1:offset+n2) = img(i, :);
        end
    else
        img_shear_temp = uint8(zeros(n1, new_n2, n3));
        for i = 1:n1
            offset = round(i * shear_factor);
            for c = 1:n3
                img_shear_temp(i, offset+1:offset+n2, c) = img(i, :, c);
            end
        end
    end
    
    max_offset = round(n1 * shear_factor);
    
    if n3 == 1 then
        img_shear = img_shear_temp(:, max_offset+1:$);
    else
        img_shear = img_shear_temp(:, max_offset+1:$, :);
    end
    
    handles.current_image = img_shear;
    imshow(img_shear);
    disp("Cisaillement appliqué !");
    handles = resume(handles);
endfunction

// seuillage------------------------------------------------------
function pb_seuillage_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img_gray = rgb2gray(img);
    else
        img_gray = img;
    end
    
    seuil = 128;
    img_seuil = img_gray > seuil;
    
    handles.current_image = img_seuil;
    imshow(img_seuil);
    handles = resume(handles);
endfunction

// ajuster le contraste de l'image---------------------------------------------
function pb_contraste_callback(handles)
    if ~isfield(handles, "current_image") then
        disp("Aucune image chargée !");
        return;
    end

    img_contraste = double(handles.current_image);


    img_contraste = img_contraste * 1.5;

    img_contraste = min(img_contraste, 255);
    img_contraste = max(img_contraste, 0);

    img_contraste = uint8(img_contraste);

    handles.current_image = img_contraste;
    imshow(img_contraste);
    handles = resume(handles);  
endfunction

// flou gaussien------------------------------------------------------
function pb_flou_gaussien_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    mask_gauss = fspecial("gaussian", [5 5], 1.5);
    
    if size(img, 3) == 3 then
        img_flou = img;
        img_flou(:,:,1) = imfilter(img(:,:,1), mask_gauss);
        img_flou(:,:,2) = imfilter(img(:,:,2), mask_gauss);
        img_flou(:,:,3) = imfilter(img(:,:,3), mask_gauss);
    else
        img_flou = imfilter(img, mask_gauss);
    end
    
    handles.current_image = img_flou;
    imshow(img_flou);
    handles = resume(handles);
endfunction


//egalisation histogramme-----------------------------------------------
function pb_egalisation_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img_gray = rgb2gray(img);
    else
        img_gray = img;
    end
    
    img_uint = uint8(img_gray * 255);
    [n1, n2] = size(img_uint);
    
    hist = zeros(256, 1);
    for i = 1:n1
        for j = 1:n2
            v = double(img_uint(i,j)) + 1;
            hist(v) = hist(v) + 1;
        end
    end
    
    hist_cum = cumsum(hist);
    total_pixels = n1 * n2;
    hist_cum_norm = hist_cum * 255 / total_pixels;
    
    img_equal = zeros(n1, n2);
    for i = 1:n1
        for j = 1:n2
            v = double(img_uint(i,j)) + 1;
            img_equal(i,j) = hist_cum_norm(v) / 255;
        end
    end
    
    handles.current_image = img_equal;
    imshow(img_equal);
    disp("Égalisation appliquée !");
    handles = resume(handles);
endfunction

function pb_convolution_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img_gray = rgb2gray(img);
    else
        img_gray = img;
    end
    
    masque = [-1 -1 -1;
              -1  8 -1;
              -1 -1 -1];
    
    img_conv = imfilter(double(img_gray), masque);
    img_conv = img_conv - min(img_conv(:));
    img_conv = img_conv / max(img_conv(:));
    
    handles.current_image = img_conv;
    imshow(img_conv);
    disp("Convolution appliquée !");
    handles = resume(handles);
endfunction

// augmenter la luminance----------------------------------------- 
function pb_luminance_plus_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    img_luminance_plus = double(img) + 20;
    
    img_luminance_plus = min(max(img_luminance_plus, 0), 255);
    
    img_luminance_plus = uint8(img_luminance_plus);
    
    handles.current_image = img_luminance_plus;
    imshow(img_luminance_plus);
    handles = resume(handles);
endfunction

//diminuer la luminance---------------------------------------------
function pb_luminance_moins_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    img_luminance_moins = double(img) - 20;
    
    img_luminance_moins = min(max(img_luminance_moins, 0), 255);
    
    img_luminance_moins = uint8(img_luminance_moins);
    
    handles.current_image = img_luminance_moins;
    imshow(img_luminance_moins);
    handles = resume(handles);
endfunction


// appliquer le filtre moyenneur----------------------------------------
function pb_moyenneur_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end

    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img = rgb2gray(img);
    end
    
   // mask = ones(3, 3) / 9;
    mask = ones(5, 5) / 25;  // Masque de taille 5x5


    img_filtered = imfilter(img, mask);
    
    handles.current_image = img_filtered;
    imshow(img_filtered);
    handles = resume(handles);
endfunction

// Contours Sobel--------------------------------------------
function pb_sobel_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img = rgb2gray(img);
        disp("Image convertie en niveaux de gris");
    end
    
    Gx = [-1 0 1; -2 0 2; -1 0 1];
    Gy = [-1 -2 -1; 0 0 0; 1 2 1];

    grad_x = conv2(double(img), Gx, 'same');
    grad_y = conv2(double(img), Gy, 'same');
    
    gradient = sqrt(grad_x.^2 + grad_y.^2);
    gradient = uint8(255 * gradient / max(gradient));
    
    handles.current_image = gradient;
    imshow(gradient);
    disp("Détection Sobel appliquée !");
    handles = resume(handles);
endfunction


// Contours Prewitt--------------------------------------------
function pb_prewitt_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img = rgb2gray(img);
        disp("Image convertie en niveaux de gris");
    end
    
    Gx = [-1 0 1; -1 0 1; -1 0 1];
    Gy = [-1 -1 -1; 0 0 0; 1 1 1];
    
    grad_x = conv2(double(img), Gx, 'same');
    grad_y = conv2(double(img), Gy, 'same');
    
    gradient = sqrt(grad_x.^2 + grad_y.^2);
    gradient = uint8(255 * gradient / max(gradient));
    
    handles.current_image = gradient;
    imshow(gradient);
    disp("Détection Prewitt appliquée !");
    handles = resume(handles);
endfunction

//Contours Laplacien---------------------------------------
function pb_laplacien_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    
    if size(img, 3) == 3 then
        img = rgb2gray(img);
        disp("Image convertie en niveaux de gris");
    end
    
    masque = [0 -1 0; -1 4 -1; 0 -1 0];
    
    laplacien = conv2(double(img), masque, 'same');
    laplacien = abs(laplacien);
    laplacien = uint8(255 * laplacien / max(laplacien));
    
    handles.current_image = laplacien;
    imshow(laplacien);
    disp("Détection Laplacien appliquée !");
    handles = resume(handles);
endfunction


// Multiplier l'image par un coef------------------------------
function pb_multiplication_coef_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    coef_str = x_dialog("Entrez le coefficient (0.1 à 5):", "1.3");
    
    if coef_str == [] then
        disp("Opération annulée.");
        return;
    end
    
    coef = evstr(coef_str);
    
    if coef <= 0 | coef > 5 then
        messagebox("Coefficient invalide ! (0.1 à 5)", "Erreur", "error");
        return;
    end
    
    result = double(handles.current_image) * coef;
    result = min(255, result);
    result = uint8(result);
    
    handles.current_image = result;
    imshow(result);
    disp("Multiplication par coefficient : " + string(coef));
    handles = resume(handles);
endfunction

// Addition d’images-------------------------------------------
function pb_addition_images_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    [filename, pathname] = uigetfile("*", "Choisir la 2ème image");
     
    if filename == "" then
        disp("Opération annulée.");
        return;
    end
    
    chemin = pathname + filesep() + filename;
    
    try
        img2 = imread(chemin);
    catch
        disp("Erreur lors du chargement de limage !");
        return;
    end
    
    img1 = handles.current_image;
    [h1, w1, c1] = size(img1);
    [h2, w2, c2] = size(img2);
    
    if c2 == 4 then
        img2 = img2(:,:,1:3);
        c2 = 3;
    end
    
    if c1 == 3 & c2 == 1 then
        img2_temp = zeros(size(img2,1), size(img2,2), 3);
        img2_temp(:,:,1) = img2;
        img2_temp(:,:,2) = img2;
        img2_temp(:,:,3) = img2;
        img2 = img2_temp;
    elseif c1 == 1 & c2 == 3 then
        img2 = rgb2gray(img2);
    end
    
    [h2, w2, c2] = size(img2);
    if h1 ~= h2 | w1 ~= w2 then
        img2 = imresize(img2, [h1, w1]);
        disp("Image 2 redimensionnée");
    end

    disp("Image 1 : " + string(size(img1,1)) + "×" + string(size(img1,2)) + "×" + string(size(img1,3)));
    disp("Image 2 : " + string(size(img2,1)) + "×" + string(size(img2,2)) + "×" + string(size(img2,3)));
    
    result = double(img1) + double(img2);
    result = min(255, result);
    result = uint8(result);
    
    handles.current_image = result;
    imshow(result);
    disp(" Addition de deux images effectuée !");
    handles = resume(handles);
endfunction


// Soustraction d’images---------------------------------
function pb_soustraction_images_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end

    [filename, pathname] = uigetfile("*", "Choisir la 2ème image");
    
    if filename == "" then
        disp("Opération annulée.");
        return;
    end
    

    chemin = pathname + filesep() + filename;
    
    try
        img2 = imread(chemin);
    catch
        disp("Erreur lors du chargement de limage !");
        return;
    end
    
    img1 = handles.current_image;
    [h1, w1, c1] = size(img1);
    [h2, w2, c2] = size(img2);
    
    // Gérer les images RGBA (4 canaux)
    if c2 == 4 then
        img2 = img2(:,:,1:3);
        c2 = 3;
    end
    
    // Harmoniser les canaux (couleur/gris)
    if c1 == 3 & c2 == 1 then
        img2_temp = zeros(size(img2,1), size(img2,2), 3);
        img2_temp(:,:,1) = img2;
        img2_temp(:,:,2) = img2;
        img2_temp(:,:,3) = img2;
        img2 = img2_temp;
    elseif c1 == 1 & c2 == 3 then
        img2 = rgb2gray(img2);
    end
    
    [h2, w2, c2] = size(img2);
    
    if h1 ~= h2 | w1 ~= w2 then
        img2 = imresize(img2, [h1, w1]);
        disp("Image 2 redimensionnée");
    end
    
    result = double(img1) - double(img2);
    
    result = max(0, result);
    result = min(255, result);
    result = uint8(result);
    
    handles.current_image = result;
    imshow(result);
    disp("Soustraction de deux images effectuée !");
    handles = resume(handles);
endfunction


//filtre medain -------------------------------------------
function pb_filtre_median_callback(handles)
    if ~isfield(handles,"current_image") then
        disp("Aucune image chargée !");
        return;
    end
    
    img = handles.current_image;
    taille = 3;
    [h, w, c] = size(img);
    img_result = img;
    pad = floor(taille / 2);
    
    if c == 3 then
        for canal = 1:3
            for i = (pad+1):(h-pad)
                for j = (pad+1):(w-pad)
                    voisinage = img((i-pad):(i+pad), (j-pad):(j+pad), canal);
                    img_result(i, j, canal) = median(voisinage(:));
                end
            end
        end
    else

        for i = (pad+1):(h-pad)
            for j = (pad+1):(w-pad)
                voisinage = img((i-pad):(i+pad), (j-pad):(j+pad));
                img_result(i, j) = median(voisinage(:));
            end
        end
    end
    
    handles.current_image = img_result;
    imshow(img_result);
    disp("Filtre médian appliqué");
    handles = resume(handles);
endfunction

// ===========================================================================================================================================================
// ===== Creation de l'interface ==================================================

// Fenetre principale
f = figure("figure_position",[100,50],"figure_size",[900,600],"auto_resize","on",...
           "background",[33],"figure_name","Traitement d Images");

delmenu(f.figure_id,gettext("File"))
delmenu(f.figure_id,gettext("?"))
delmenu(f.figure_id,gettext("Tools"))
toolbar(f.figure_id,"off")

// Initialisation des handles
handles.dummy = 0;


// Zone d’affichage image
handles.Axes = newaxes();
handles.Axes.margins = [0 0 0 0];
handles.Axes.axes_bounds = [0.01, 0.05, 0.68, 0.90];

frame_panel = uicontrol(f,"unit","normalized","Style","frame",...
                        "Position",[0.70, 0.05, 0.28, 0.90],...
                        "BackgroundColor",[0.9,0.9,0.9]);

slider_scroll = uicontrol(f,"unit","normalized","Style","slider",...
                          "Position",[0.97, 0.05, 0.02, 0.90],...
                          "Min",0,"Max",100,"Value",100,...
                          "SliderStep",[0.05,0.2],...
                          "Callback","scroll_panel(handles)");

handles.slider_scroll = slider_scroll;


// Liste des boutons
button_list = list();
y_start = 0.85;
button_height = 0.08;
button_spacing = 0.02;


//========================================= Section  : import / expo ===============================================

handles.label_import = uicontrol(f,"unit","normalized","Style","text",...
                    "Position",[0.71, y_start, 0.25, 0.04],...
                    "BackgroundColor",[0.3,0.3,0.3],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,"FontWeight","bold",...
                    "String"," IMPORT / EXPORT");
button_list($+1) = struct("handle",handles.label_import, "y_base",y_start);


//---------------
y_start = y_start - button_height - button_spacing;
handles.pb_select = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Select Image",...
                    "Callback","pb_select_callback(handles)");
button_list($+1) = struct("handle",handles.pb_select, "y_base",y_start);

//----------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_save = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.8,0.2],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,"FontWeight","bold",...
                    "String","Save Image",...
                    "Callback","pb_save_callback(handles)");
button_list($+1) = struct("handle",handles.pb_save, "y_base",y_start);

//------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_reset = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.9,0.4,0.2],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Reset Image",...
                    "Callback","pb_reset_callback(handles)");
button_list($+1) = struct("handle",handles.pb_reset, "y_base",y_start);


//===================================== Section histogramme ========================================================
y_start = y_start - 0.03;
y_start = y_start - button_height - button_spacing;
handles.label_histo = uicontrol(f,"unit","normalized","Style","text",...
                    "Position",[0.71, y_start, 0.25, 0.04],...
                    "BackgroundColor",[0.3,0.3,0.3],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,"FontWeight","bold",...
                    "String"," HISTOGRAMME");
button_list($+1) = struct("handle",handles.label_histo, "y_base",y_start);


//------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_hist = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Histogram",...
                    "Callback","pb_hist_callback(handles)");
button_list($+1) = struct("handle",handles.pb_hist, "y_base",y_start);


//------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_egalisation = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Égalisation Histo",...
                    "Callback","pb_egalisation_callback(handles)");
button_list($+1) = struct("handle",handles.pb_egalisation, "y_base",y_start);

//==================================== Section Transformation  =================================================
y_start = y_start - 0.03;
y_start = y_start - button_height - button_spacing;
handles.label_transformations = uicontrol(f,"unit","normalized","Style","text",...
                    "Position",[0.71, y_start, 0.25, 0.04],...
                    "BackgroundColor",[0.3,0.3,0.3],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,"FontWeight","bold",...
                    "String"," TRANSFORMATIONS");
button_list($+1) = struct("handle",handles.label_transformations, "y_base",y_start);


//---------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_flip_vertical = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Flip Vertical",...
                    "Callback","pb_flip_vertical_callback(handles)");
button_list($+1) = struct("handle",handles.pb_flip_vertical, "y_base",y_start);


//-----------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_flip_horizontal = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Flip Horizontal",...
                    "Callback","pb_flip_horizontal_callback(handles)");
button_list($+1) = struct("handle",handles.pb_flip_horizontal, "y_base",y_start);


//------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_rotation = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Rotation 90°",...
                    "Callback","pb_rotation_callback(handles)");
button_list($+1) = struct("handle",handles.pb_rotation, "y_base",y_start);

//------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_rotation_angle = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Rotation Angle",...
                    "Callback","pb_rotation_angle_callback(handles)");
button_list($+1) = struct("handle",handles.pb_rotation_angle, "y_base",y_start);


//========================================= Section filtres ========================================================
y_start = y_start - 0.03;
y_start = y_start - button_height - button_spacing;
handles.label_filtres = uicontrol(f,"unit","normalized","Style","text",...
                    "Position",[0.71, y_start, 0.25, 0.04],...
                    "BackgroundColor",[0.3,0.3,0.3],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,"FontWeight","bold",...
                    "String"," FILTRES");
button_list($+1) = struct("handle",handles.label_filtres, "y_base",y_start);



//---------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_rgb2gray = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","RGB 2 Gray",...
                    "Callback","pb_rgb2gray_callback(handles)");
button_list($+1) = struct("handle",handles.pb_rgb2gray, "y_base",y_start);

y_start = y_start - button_height - button_spacing;
handles.pb_rgb2hsv = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","RGB 2 HSV",...
                    "Callback","pb_rbg2hsv_callback(handles)");
button_list($+1) = struct("handle",handles.pb_rgb2hsv, "y_base",y_start);

//--------------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_imageNegtive = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Image -VE",...
                    "Callback","pb_imageNegtive_callback(handles)");
button_list($+1) = struct("handle",handles.pb_imageNegtive, "y_base",y_start);


//-------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_HighPassFilter = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","High Pass Filter",...
                    "Callback","pb_HighPassFilter_callback(handles)");
button_list($+1) = struct("handle",handles.pb_HighPassFilter, "y_base",y_start);
//-------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_SaltandPepper = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","bruit sel poivre",...
                    "Callback","pb_SaltandPepper_callback(handles)");
button_list($+1) = struct("handle",handles.pb_SaltandPepper, "y_base",y_start);

//---------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_gaussianNoise = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","bruit gaussien",...
                    "Callback","pb_gaussianNoise_callback(handles)");
button_list($+1) = struct("handle",handles.pb_gaussianNoise, "y_base",y_start);

//----------------------------------------------

y_start = y_start - button_height - button_spacing;
handles.pb_flou_gaussien = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Flou Gaussien",...
                    "Callback","pb_flou_gaussien_callback(handles)");
button_list($+1) = struct("handle",handles.pb_flou_gaussien, "y_base",y_start);


//-------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_contraste = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Contraste",...
                    "Callback","pb_contraste_callback(handles)");
button_list($+1) = struct("handle",handles.pb_contraste, "y_base",y_start);

//--------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_luminance_plus = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Luminance +",...
                    "Callback","pb_luminance_plus_callback(handles)");
button_list($+1) = struct("handle",handles.pb_luminance_plus, "y_base",y_start);

//--------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_luminance_moins = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Luminance -",...
                    "Callback","pb_luminance_moins_callback(handles)");
button_list($+1) = struct("handle",handles.pb_luminance_moins, "y_base",y_start);


//-----------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_convolution = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Convolution",...
                    "Callback","pb_convolution_callback(handles)");
button_list($+1) = struct("handle",handles.pb_convolution, "y_base",y_start);


y_start = y_start - button_height - button_spacing;
handles.pb_seuillage = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Seuillage",...
                    "Callback","pb_seuillage_callback(handles)");
button_list($+1) = struct("handle",handles.pb_seuillage, "y_base",y_start);

//--------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_cisaillement = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Cisaillement",...
                    "Callback","pb_cisaillement_callback(handles)");
button_list($+1) = struct("handle",handles.pb_cisaillement, "y_base",y_start);


//--------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_moyenneur = uicontrol(f,"unit","normalized","Style","pushbutton",...
    "Position",[0.71, y_start, 0.25, button_height],...
    "BackgroundColor",[0.2,0.6,0.9],...
    "ForegroundColor",[1,1,1],...
    "FontName","Tahoma","FontSize",11,...
    "String","Filtre Moyenneur",...
    "Callback","pb_moyenneur_callback(handles)");
button_list($+1) = struct("handle",handles.pb_moyenneur, "y_base",y_start);


//-----------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_filtre_median = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Filtre Médian",...
                    "Callback","pb_filtre_median_callback(handles)");
button_list($+1) = struct("handle",handles.pb_filtre_median, "y_base",y_start);

//---------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_sobel = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Sobel",...
                    "Callback","pb_sobel_callback(handles)");
button_list($+1) = struct("handle",handles.pb_sobel, "y_base",y_start);

//-------------------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_prewitt = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Prewitt",...
                    "Callback","pb_prewitt_callback(handles)");
button_list($+1) = struct("handle",handles.pb_prewitt, "y_base",y_start);

y_start = y_start - button_height - button_spacing;
handles.pb_laplacien = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Laplacien",...
                    "Callback","pb_laplacien_callback(handles)");
button_list($+1) = struct("handle",handles.pb_laplacien, "y_base",y_start);





//============================================ Sestion :operation ===============================================
y_start = y_start - 0.05;
y_start = y_start - button_height - button_spacing;
handles.label_operations = uicontrol(f,"unit","normalized","Style","text",...
                    "Position",[0.71, y_start, 0.25, 0.04],...
                    "BackgroundColor",[0.3,0.3,0.3],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,"FontWeight","bold",...
                    "String","▼ OPÉRATIONS");
button_list($+1) = struct("handle",handles.label_operations, "y_base",y_start);



//------------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_multiplication_coef = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Multiplication Coef",...
                    "Callback","pb_multiplication_coef_callback(handles)");
button_list($+1) = struct("handle",handles.pb_multiplication_coef, "y_base",y_start);


//---------------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_addition_images = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Addition Images",...
                    "Callback","pb_addition_images_callback(handles)");
button_list($+1) = struct("handle",handles.pb_addition_images, "y_base",y_start);

//-------------------------------------------------------
y_start = y_start - button_height - button_spacing;
handles.pb_soustraction_images = uicontrol(f,"unit","normalized","Style","pushbutton",...
                    "Position",[0.71, y_start, 0.25, button_height],...
                    "BackgroundColor",[0.2,0.6,0.9],...
                    "ForegroundColor",[1,1,1],...
                    "FontName","Tahoma","FontSize",11,...
                    "String","Soustraction Images",...
                    "Callback","pb_soustraction_images_callback(handles)");
button_list($+1) = struct("handle",handles.pb_soustraction_images, "y_base",y_start);

handles.button_list = button_list;











