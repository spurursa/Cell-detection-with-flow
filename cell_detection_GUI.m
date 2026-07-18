%% Main Script - GUI Implementation Flow_Detection_Flow 2025.03.20 XIONG Chenwei 
function cell_detection_GUI()
    % Initialize variables
    vid = [];
    frame_num = 1;
    tile_size = 6; % 6x6 pixel regions
    intensity_threshold = 100; 
    cluster_distance_threshold = 7; % Pixels to group tiles into clusters
    distance_threshold = 150;
    exit_zone = []; % Exit zone will be dynamically set after video is loaded
    total_count = 0;
    current_id = 1;
    previous_clusters = struct('Centroid', [], 'ID', [], 'Lane', []);
    is_running = false; % State for detection loop
    background = [];
    all_counted_ids = []; % Track all counted IDs globally
    lane_count = 20; % Number of lanes
    lane_width = []; % Width of each lane

    % Create GUI
    fig = figure('Name', 'Cell Detection GUI', 'NumberTitle', 'off', ...
        'Position', [100, 100, 1000, 600], 'Resize', 'off', 'CloseRequestFcn', @closeGUI);
    axes_handle = axes('Units', 'pixels', 'Position', [50, 150, 700, 400]);
    uicontrol('Style', 'pushbutton', 'String', 'Load Video', ...
        'Position', [50, 50, 100, 30], 'Callback', @loadVideo);
    uicontrol('Style', 'pushbutton', 'String', 'Previous Frame', ...
        'Position', [200, 50, 100, 30], 'Callback', @previousFrame);
    uicontrol('Style', 'pushbutton', 'String', 'Next Frame', ...
        'Position', [350, 50, 100, 30], 'Callback', @nextFrame);
    toggle_button = uicontrol('Style', 'togglebutton', 'String', 'Run', ...
        'Position', [500, 50, 100, 30], 'Callback', @toggleDetection);
    uicontrol('Style', 'pushbutton', 'String', 'Quit', ...
        'Position', [650, 50, 100, 30], 'Callback', @closeGUI);
    uicontrol('Style', 'pushbutton', 'String', 'Set Intensity Threshold', ...
        'Position', [850, 50, 150, 30], 'Callback', @setIntensityThreshold);
    
    % New button for setting cluster_distance_threshold
    uicontrol('Style', 'pushbutton', 'String', 'Set Cluster Distance Threshold', ...
        'Position', [850, 100, 150, 30], 'Callback', @setClusterDistanceThreshold);

    % Shared data for callbacks
    gui_data = struct('vid', vid, 'frame_num', frame_num, 'total_count', total_count, ...
        'tile_size', tile_size, 'intensity_threshold', intensity_threshold, ...
        'cluster_distance_threshold', cluster_distance_threshold, ...
        'current_id', current_id, 'previous_clusters', previous_clusters, ...
        'background', background, 'exit_zone', exit_zone, 'is_running', is_running, ...
        'axes_handle', axes_handle, 'toggle_button', toggle_button, 'all_counted_ids', all_counted_ids, ...
        'lane_count', lane_count, 'lane_width', lane_width, 'distance_threshold', distance_threshold);
    
    guidata(fig, gui_data);

    % Callback functions
    function loadVideo(~, ~)
        % Load video
        [file, path] = uigetfile('*.avi', 'Select Video File');
        if isequal(file, 0)
            return; % User canceled
        end
        video_path = fullfile(path, file);
        vid = VideoReader(video_path);
        
        % Update GUI data
        gui_data = guidata(fig);
        gui_data.vid = vid;
        gui_data.frame_num = 1;
        gui_data.exit_zone = vid.Height - 100;
        gui_data.background = computeTileBackground(vid, tile_size, 50);
        gui_data.all_counted_ids = []; % Reset counted IDs when new video is loaded
        gui_data.lane_width = vid.Width / gui_data.lane_count; % Set lane width
        guidata(fig, gui_data);
        
        % Display the first frame
        displayFrame();
    end

    function previousFrame(~, ~)
        % Move to the previous frame
        gui_data = guidata(fig);
        if isempty(gui_data.vid)
            return;
        end
        gui_data.frame_num = max(1, gui_data.frame_num - 1);
        guidata(fig, gui_data);
        displayFrame();
    end

    function nextFrame(~, ~)
        % Move to the next frame
        gui_data = guidata(fig);
        if isempty(gui_data.vid)
            return;
        end
        gui_data.frame_num = min(gui_data.vid.NumFrames, gui_data.frame_num + 1);
        guidata(fig, gui_data);
        displayFrame();
    end

    function toggleDetection(~, ~)
        % Start or stop detection
        gui_data = guidata(fig);
        if isempty(gui_data.vid)
            return;
        end

        if gui_data.is_running
            gui_data.is_running = false;
            set(gui_data.toggle_button, 'String', 'Run');
        else
            gui_data.is_running = true;
            set(gui_data.toggle_button, 'String', 'Stop');
            guidata(fig, gui_data);
            runDetection();
        end
        guidata(fig, gui_data);
    end

    function runDetection()
        gui_data = guidata(fig);
        while gui_data.is_running && gui_data.frame_num <= gui_data.vid.NumFrames
            % Process current frame
            frame = read(gui_data.vid, gui_data.frame_num);
            gray_frame = rgb2gray(frame);
            
            % Detect active tiles
            active_tiles = detectActiveTiles(gray_frame, gui_data.background, ...
                gui_data.tile_size, gui_data.intensity_threshold);
            
            % Cluster tiles using cluster_distance_threshold
            [current_clusters, cluster_mask] = clusterTiles(active_tiles, ...
                gui_data.tile_size, gui_data.cluster_distance_threshold, gui_data.lane_width);
            
            % Track clusters and count cells
            [gui_data.total_count, gui_data.current_id, gui_data.previous_clusters, gui_data.all_counted_ids] = ...
                trackClusters(current_clusters, gui_data.previous_clusters, ...
                gui_data.exit_zone, gui_data.total_count, gui_data.current_id, ...
                gui_data.distance_threshold, gui_data.all_counted_ids, ... % Use distance_threshold here
                gui_data.lane_width, gui_data.lane_count);
            
            % Visualize results
            imshow(frame, 'Parent', gui_data.axes_handle);
            hold on;
            visualizeTiles(frame, active_tiles, cluster_mask, gui_data.tile_size, ...
                gui_data.exit_zone, gui_data.total_count, gui_data.frame_num);
            hold off;
            
            % Update frame number
            gui_data.frame_num = gui_data.frame_num + 1;
            guidata(fig, gui_data);
            pause(0.1); % To avoid CPU overload
        end
    end

    function closeGUI(~, ~)
        % Close the GUI
        gui_data = guidata(fig);
        gui_data.is_running = false;
        guidata(fig, gui_data);
        delete(fig);
    end

    function displayFrame()
        % Display the specified frame
        gui_data = guidata(fig);
        if isempty(gui_data.vid)
            return;
        end
        frame = read(gui_data.vid, gui_data.frame_num);
        imshow(frame, 'Parent', gui_data.axes_handle);
        title(gui_data.axes_handle, sprintf('Frame %d', gui_data.frame_num));
    end

    function setIntensityThreshold(~, ~)
        % Prompt user for new intensity threshold
        new_threshold = inputdlg('Enter new intensity threshold (0-255):', ...
            'Set Intensity Threshold', [1 35], {num2str(gui_data.intensity_threshold)});
        
        if ~isempty(new_threshold)
            new_threshold_value = str2double(new_threshold{1});
            if new_threshold_value >= 0 && new_threshold_value <= 25500
                gui_data = guidata(fig);
                gui_data.intensity_threshold = new_threshold_value;
                guidata(fig, gui_data);
                msgbox(sprintf('Intensity threshold set to %d', new_threshold_value), 'Success');
            else
                msgbox('Please enter a valid intensity threshold between 0 and 255.', 'Error', 'error');
            end
        end
    end

    function setClusterDistanceThreshold(~, ~)
        % Prompt user for new cluster distance threshold
        new_threshold = inputdlg('Enter new cluster distance threshold (pixels):', ...
            'Set Cluster Distance Threshold', [1 35], {num2str(gui_data.cluster_distance_threshold)});
        
        if ~isempty(new_threshold)
            new_threshold_value = str2double(new_threshold{1});
            if new_threshold_value >= 1 % Assuming a minimum threshold of 1 pixel
                gui_data = guidata(fig);
                gui_data.cluster_distance_threshold = new_threshold_value;
                guidata(fig, gui_data);
                msgbox(sprintf('Cluster distance threshold set to %d pixels', new_threshold_value), 'Success');
            else
                msgbox('Please enter a valid cluster distance threshold greater than 0.', 'Error', 'error');
            end
        end
    end
end