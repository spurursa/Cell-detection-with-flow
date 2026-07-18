%% clusterTiles 2025.03.20 XIONG Chenwei 
function [clusters, cluster_mask] = clusterTiles(active_tiles, tile_size, cluster_distance_threshold, lane_width)
    % Group adjacent active tiles into clusters
    [rows, cols] = find(active_tiles);
    tile_centroids = [cols * tile_size - tile_size / 2, rows * tile_size - tile_size / 2];
    
    if ~isempty(tile_centroids)
        cluster_idx = dbscan(tile_centroids, cluster_distance_threshold * 1.5, 1);
    else
        cluster_idx = [];
    end
    
    clusters = struct('Centroid', {}, 'TileIndices', {}, 'ID', {}, 'Lane', {});
    cluster_mask = zeros(size(active_tiles));
    unique_clusters = unique(cluster_idx(cluster_idx > 0));
    
    for i = 1:length(unique_clusters)
        cluster_id = unique_clusters(i);
        mask = cluster_idx == cluster_id;
        clusters(i).Centroid = mean(tile_centroids(mask, :), 1);
        clusters(i).TileIndices = [rows(mask), cols(mask)];
        clusters(i).ID = [];
        clusters(i).Lane = assignLane(clusters(i).Centroid(1), lane_width);
        cluster_mask(rows(mask), cols(mask)) = cluster_id;
    end
end
