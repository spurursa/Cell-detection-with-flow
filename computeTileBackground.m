%% computeTileBackground 2025.03.20 XIONG Chenwei 
function background = computeTileBackground(vid, tile_size, num_frames)
    % Compute average background for each tile
    num_cols = floor(vid.Width / tile_size);
    num_rows = floor(vid.Height / tile_size);
    
    % Collect tile intensities
    tile_intensities = zeros(num_rows, num_cols, num_frames);
    for i = 1:num_frames
        frame = rgb2gray(read(vid, i));
        for row = 1:num_rows
            for col = 1:num_cols
                y_range = (row-1)*tile_size + 1 : row*tile_size;
                x_range = (col-1)*tile_size + 1 : col*tile_size;
                tile = frame(y_range, x_range);
                tile_intensities(row, col, i) = sum(tile(:));
            end
        end
    end
    
    % Compute average background
    background = mean(tile_intensities, 3);
end
