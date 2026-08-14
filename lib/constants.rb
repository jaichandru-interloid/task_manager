# frozen_string_literal: true

PRIORITIES = { 'high' => 3, 'medium' => 2, 'low' => 1 }.freeze # numbers let us compare
STATUSES   = %w[todo doing done].freeze # the order tasks move through