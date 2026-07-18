%trackClusters 2025.03.20 XIONG Chenwei

function [total_count, current_id, previous_clusters, all_counted_ids] = trackClusters(current_clusters, previous_clusters, ...
    exit_zone, total_count, current_id, distance_threshold, all_counted_ids, lane_width, lane_count)
    
    % Initialize previous data
    if isempty(previous_clusters)
        prev_centroids = zeros(0, 2);
        prev_ids = [];
        prev_lanes = [];
    else
        prev_centroids = vertcat(previous_clusters.Centroid);
        prev_ids = [previous_clusters.ID];
        prev_lanes = [previous_clusters.Lane];
    end
    
    % Initialize current data
    if isempty(current_clusters)
        curr_centroids = zeros(0, 2);
        curr_ids = [];
        curr_lanes = [];
    else
        curr_centroids = vertcat(current_clusters.Centroid);
        curr_ids = [current_clusters.ID];
        curr_lanes = [current_clusters.Lane];
    end
    
    % Predict next positions for previous clusters
    if ~isempty(prev_centroids)
        predicted_centroids = prev_centroids; % Default: no motion
        for i = 1:length(previous_clusters)
            if size(previous_clusters(i).Trajectory, 1) > 1
                % Calculate velocity (simple linear motion model)
                trajectory = previous_clusters(i).Trajectory;
                velocity = trajectory(end, :) - trajectory(end-1, :);
                predicted_centroids(i, :) = trajectory(end, :) + velocity;
            end
        end
    else
        predicted_centroids = zeros(0, 2);
    end
    
    % Match predicted centroids to current centroids using distance_threshold
    if ~isempty(curr_centroids)
        cost = pdist2(predicted_centroids, curr_centroids);
        [assignments, ~] = matchpairs(cost, distance_threshold);
        
        % Assign previous IDs and update trajectories
        for i = 1:size(assignments, 1)
            prev_idx = assignments(i, 1);
            curr_idx = assignments(i, 2);
            % Check if they are in the same lane
            if prev_lanes(prev_idx) == curr_lanes(curr_idx)
                current_clusters(curr_idx).ID = previous_clusters(prev_idx).ID; % Same ID
            else
                current_clusters(curr_idx).ID = current_id; % New ID
                current_id = current_id + 1; % Increment ID for new bacterium
            end
            current_clusters(curr_idx).Trajectory = [previous_clusters(prev_idx).Trajectory; current_clusters(curr_idx).Centroid];
        end
    end
    
    % Assign new IDs to unmatched clusters
    for i = 1:length(current_clusters)
        if isempty(current_clusters(i).ID)
            current_clusters(i).ID = current_id;
            current_clusters(i).Trajectory = current_clusters(i).Centroid;
            current_id = current_id + 1;
        end
    end
    
    % Check for exit crossings using full trajectory
    for i = 1:length(current_clusters)
        cluster_id = current_clusters(i).ID;
        trajectory = current_clusters(i).Trajectory;
        
        % Skip already counted clusters
        if ismember(cluster_id, all_counted_ids)
            continue;
        end
        
        % Check if trajectory crosses the exit zone
        if size(trajectory, 1) >= 1
            y_curr = trajectory(end, 2); % Current Y position of the cluster
            if y_curr > exit_zone
                % Count the bacterium and mark it as counted
                total_count = total_count + 1;
                all_counted_ids = [all_counted_ids, cluster_id];
            end
        end
    end
    
    previous_clusters = current_clusters;
end