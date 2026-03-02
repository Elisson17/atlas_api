puts "Cleaning database..."
[ Activity, Comment, CardLabel, Card, Label, Column, BoardFavorite, BoardMember, Board, Notification, RefreshToken, User ].each(&:delete_all)

puts "Creating users..."
main_user = User.create!(
  email: "admin@atlas.dev",
  password: "password123",
  first_name: "Admin",
  last_name: "Atlas",
  username: "admin",
  confirmed_at: Time.current,
  online_status: :online
)

users = 9.times.map do |i|
  User.create!(
    email: Faker::Internet.unique.email,
    password: "password123",
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name,
    username: Faker::Internet.unique.username(specifier: 3..20, separators: %w[_]),
    confirmed_at: Time.current,
    online_status: [ :offline, :online, :away ].sample
  )
end

all_users = [ main_user ] + users
puts "  #{all_users.size} users created"

puts "Creating personal boards..."
personal_boards = 5.times.map do
  main_user.owned_boards.create!(
    name: Faker::App.name,
    description: Faker::Lorem.paragraph(sentence_count: 2),
    board_type: :personal
  )
end

puts "Creating team boards..."
team_boards = 5.times.map do
  board = main_user.owned_boards.create!(
    name: "#{Faker::Company.buzzword.capitalize} #{Faker::Hacker.noun.capitalize}",
    description: Faker::Lorem.paragraph(sentence_count: 3),
    board_type: :team
  )

  members = users.sample(rand(3..6))
  members.each do |user|
    board.board_members.create!(user: user, role: [ :member, :member, :admin ].sample)
  end

  board
end

other_boards = 5.times.map do
  owner = users.sample
  board = owner.owned_boards.create!(
    name: Faker::App.name,
    description: Faker::Lorem.paragraph(sentence_count: 2),
    board_type: [ :personal, :team ].sample
  )

  if board.team?
    [ main_user, *users.sample(rand(2..4)) ].uniq.each do |user|
      next if user.id == owner.id

      board.board_members.create!(user: user, role: :member)
    end
  end

  board
end

all_boards = personal_boards + team_boards + other_boards
puts "  #{all_boards.size} boards created"

puts "Creating favorites..."
all_boards.sample(6).each_with_index do |board, idx|
  BoardFavorite.create!(user: main_user, board: board, position: idx)
end

column_names = [
  [ "Backlog", "To Do", "In Progress", "Review", "Done" ],
  [ "Ideas", "Planning", "Development", "Testing", "Deployed" ],
  [ "New", "Active", "Resolved", "Closed" ],
  [ "Incoming", "Triaged", "Working On", "Completed", "Archived" ],
  [ "Draft", "In Review", "Approved", "Published" ]
]

label_presets = [
  { name: "Bug", color: "#ef4444" },
  { name: "Feature", color: "#3b82f6" },
  { name: "Improvement", color: "#8b5cf6" },
  { name: "Urgent", color: "#f97316" },
  { name: "Documentation", color: "#06b6d4" },
  { name: "Design", color: "#ec4899" },
  { name: "Backend", color: "#10b981" },
  { name: "Frontend", color: "#f59e0b" }
]

priorities = [ nil, :urgent, :high, :medium, :low ]

puts "Creating columns, labels, and cards..."
all_boards.each do |board|
  cols = column_names.sample
  columns = cols.each_with_index.map do |name, pos|
    board.columns.create!(name: name, color: Faker::Color.hex_color, position: pos)
  end

  labels = label_presets.sample(rand(4..7)).map do |preset|
    board.labels.create!(name: preset[:name], color: preset[:color])
  end

  board_members_ids = [ board.owner_id ] + board.board_members.pluck(:user_id)

  columns.each do |column|
    rand(3..10).times do |pos|
      creator = User.find(board_members_ids.sample)
      assignee = rand > 0.3 ? User.find(board_members_ids.sample) : nil
      start = rand > 0.5 ? rand(10..30).days.ago.to_date : nil
      due = start ? start + rand(5..20).days : nil

      card = column.cards.create!(
        title: Faker::Lorem.sentence(word_count: rand(3..8)).chomp("."),
        description: rand > 0.3 ? Faker::Lorem.paragraphs(number: rand(1..3)).join("\n\n") : nil,
        priority: priorities.sample,
        position: pos,
        creator: creator,
        assignee: assignee,
        start_date: start,
        due_date: due
      )

      labels.sample(rand(0..3)).each do |label|
        CardLabel.create!(card: card, label: label)
      rescue ActiveRecord::RecordInvalid
        next
      end

      rand(0..4).times do
        commenter = User.find(board_members_ids.sample)
        card.comments.create!(
          user: commenter,
          body: Faker::Lorem.paragraph(sentence_count: rand(1..3))
        )
      end

      card.activities.create!(user: creator, action: :card_created, metadata: {})

      if assignee
        card.activities.create!(
          user: creator,
          action: :assignee_changed,
          metadata: { from: nil, to: assignee.username }
        )
      end

      if card.priority.present?
        card.activities.create!(
          user: creator,
          action: :priority_changed,
          metadata: { from: nil, to: card.priority }
        )
      end
    end
  end
end

puts "Creating notifications..."
all_users.each do |user|
  rand(3..8).times do
    board = all_boards.sample
    card = Card.order("RANDOM()").first

    Notification.create!(
      user: user,
      board: board,
      card: card,
      notification_type: Notification.notification_types.keys.sample,
      message: [
        "You were assigned to '#{card&.title&.truncate(30)}'",
        "New comment on '#{card&.title&.truncate(30)}'",
        "#{Faker::Name.first_name} joined #{board.name}",
        "Card '#{card&.title&.truncate(30)}' was updated",
        "You were mentioned in a comment"
      ].sample,
      read_at: rand > 0.4 ? rand(1..7).days.ago : nil
    )
  end
end

puts "Creating refresh tokens..."
all_users.first(3).each do |user|
  2.times do
    RefreshToken.create!(
      user: user,
      token_digest: Digest::SHA256.hexdigest(SecureRandom.hex(32)),
      expires_at: 30.days.from_now,
      ip_address: Faker::Internet.ip_v4_address,
      user_agent: Faker::Internet.user_agent
    )
  end
end

puts ""
puts "Seed complete!"
puts "  Users: #{User.count}"
puts "  Boards: #{Board.count}"
puts "  Columns: #{Column.count}"
puts "  Cards: #{Card.count}"
puts "  Labels: #{Label.count}"
puts "  Comments: #{Comment.count}"
puts "  Activities: #{Activity.count}"
puts "  Notifications: #{Notification.count}"
puts ""
puts "Login: admin@atlas.dev / password123"
