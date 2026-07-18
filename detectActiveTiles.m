%% detectActiveTiles 2025.03.20 XIONG Chenwei 
function active_tiles = detectActiveTiles(frame, background, tile_size, intensity_threshold)
    % Detect active tiles using ratio threshold
    num_cols = size(background, 2);
    num_rows = size(background, 1);
    active_tiles = false(num_rows, num_cols);
    
    for row = 1:num_rows
        for col = 1:num_cols
            y_range = (row-1)*tile_size + 1 : row*tile_size;
            x_range = (col-1)*tile_size + 1 : col*tile_size;
            current_tile = frame(y_range, x_range);
            
            current_sum = sum(current_tile(:));
            background_sum = background(row, col);
            
            % Avoid division by zero (if background is zero, use small epsilon)
            if background_sum == 0
                background_sum = eps;
            end
            
            ratio = current_sum / background_sum;
            
            % Check if ratio exceeds threshold bounds
            if (ratio > (1 + intensity_threshold)) || (ratio < (1 - intensity_threshold))
                active_tiles(row, col) = true;
            end
        end
    end
    
    % Merge adjacent active tiles
    se = strel('disk', 1);
    active_tiles = imdilate(active_tiles, se);
end
