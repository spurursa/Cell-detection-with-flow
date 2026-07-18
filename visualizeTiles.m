%visualizeTiles 2025.03.20 XIONG Chenwei

function visualizeTiles(frame, active_tiles, cluster_mask, tile_size, exit_zone, total_count, frame_num)
    imshow(frame);
    hold on;
    
    % Draw active tiles
    [rows, cols] = find(active_tiles);
    for i = 1:length(rows)
        y = (rows(i)-1) * tile_size + 1;
        x = (cols(i)-1) * tile_size + 1;
        rectangle('Position', [x, y, tile_size, tile_size], ...
                  'EdgeColor', 'y', 'LineWidth', 0.1, 'FaceColor', 'none'); % Set FaceColor to 'none'
    end

    % Draw cluster boundaries
    unique_clusters = unique(cluster_mask(cluster_mask > 0));
    for i = 1:length(unique_clusters)
        [y, x] = find(cluster_mask == unique_clusters(i));
        centroid_x = mean(x) * tile_size - tile_size/2;
        centroid_y = mean(y) * tile_size - tile_size/2;
        text(centroid_x, centroid_y, num2str(unique_clusters(i)), ...
            'Color', 'r', 'FontSize', 10);
    end
    
    % Draw exit zone and display info
    line([1, size(frame, 2)], [exit_zone, exit_zone], 'Color', 'g', 'LineWidth', 2);
    text(10, 30, sprintf('Frame: %d | Count: %d', frame_num, total_count), ...
        'Color', 'w', 'FontSize', 14, 'FontWeight', 'bold');
    
    hold off;
    drawnow;
end