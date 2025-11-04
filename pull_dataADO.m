function data = pull_dataADO()
    % Parses a behavioral log file to extract delays and choices.
    file_path = "/Users/lily/Desktop/senior_project/data/R895-2025-07-15-RRow-behavior.txt";
    
    offer_pattern = 'OFFER PRESENTED: (\d+) s at OZ \d';
    accept_pattern = 'ACCEPT: \d+ s to reward';
    skip_pattern = 'SKIP out of OZ \d';

    delays = [];
    choices = [];
    current_delay = nan;

    fid = fopen(file_path, 'r');
    if fid == -1
        error('Could not open file: %s', file_path);
    end

    tline = fgetl(fid);
    while ischar(tline)
        offer_match = regexp(tline, offer_pattern, 'tokens');
        if ~isempty(offer_match)
            current_delay = str2double(offer_match{1}{1});
        end

        if ~isnan(current_delay)
            if ~isempty(regexp(tline, accept_pattern, 'once'))
                delays(end+1, 1) = current_delay;
                choices(end+1, 1) = 1;
                current_delay = nan;
            elseif ~isempty(regexp(tline, skip_pattern, 'once'))
                delays(end+1, 1) = current_delay;
                choices(end+1, 1) = 0;
                current_delay = nan;
            end
        end
        tline = fgetl(fid);
    end
    fclose(fid);

    data = table(delays, choices, 'VariableNames', {'delay', 'choice'});
end